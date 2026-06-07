import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../database/database_helper.dart';
import '../../models/model.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseHelper();
  final _picker = ImagePicker();

  late TextEditingController _nameCtrl,
      _skuCtrl,
      _categoryCtrl,
      _costCtrl,
      _priceCtrl,
      _stockCtrl,
      _thresholdCtrl,
      _descCtrl;
  String? _imagePath;
  bool _isSaving = false;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _skuCtrl = TextEditingController(text: p?.sku ?? '');
    _categoryCtrl = TextEditingController(text: p?.category ?? '');
    _costCtrl = TextEditingController(text: p?.costPrice.toString() ?? '');
    _priceCtrl = TextEditingController(text: p?.sellingPrice.toString() ?? '');
    _stockCtrl = TextEditingController(text: p?.stock.toString() ?? '0');
    _thresholdCtrl = TextEditingController(
      text: p?.lowStockThreshold.toString() ?? '5',
    );
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _imagePath = p?.imageUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _categoryCtrl.dispose();
    _costCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _thresholdCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder:
          (ctx) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera, color: Color(0xFFFF6B35)),
                  title: const Text('Take Photo'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final img = await _picker.pickImage(
                      source: ImageSource.camera,
                    );
                    if (img != null) setState(() => _imagePath = img.path);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: Color(0xFFFF6B35),
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final img = await _picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (img != null) setState(() => _imagePath = img.path);
                  },
                ),
                if (_imagePath != null)
                  ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text(
                      'Remove Image',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _imagePath = null);
                    },
                  ),
              ],
            ),
          ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final product = Product(
      id: widget.product?.id ?? const Uuid().v4(),
      sku: _skuCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      costPrice: double.parse(_costCtrl.text),
      sellingPrice: double.parse(_priceCtrl.text),
      stock: int.parse(_stockCtrl.text),
      lowStockThreshold: int.parse(_thresholdCtrl.text),
      imageUrl: _imagePath,
      description: _descCtrl.text.trim(),
      isActive: true,
      createdAt: widget.product?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (isEditing) {
        await _db.updateProduct(product);
      } else {
        await _db.insertProduct(product);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Product' : 'Add Product',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
                    ),
                    image:
                        _imagePath != null
                            ? DecorationImage(
                              image: _getImageProvider(),
                              fit: BoxFit.cover,
                            )
                            : null,
                  ),
                  child:
                      _imagePath == null
                          ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                color: Colors.white,
                                size: 48,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Add Product Image',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          )
                          : Stack(
                            children: [
                              Positioned(
                                top: 12,
                                right: 12,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color(0xFFFF6B35),
                                    ),
                                    onPressed: _pickImage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                ),
              ),
              const SizedBox(height: 24),

              _buildTextField('Product Name *', _nameCtrl, Icons.shopping_bag),
              const SizedBox(height: 16),
              _buildTextField('SKU *', _skuCtrl, Icons.qr_code),
              const SizedBox(height: 16),
              _buildTextField('Category *', _categoryCtrl, Icons.category),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      'Cost Price *',
                      _costCtrl,
                      Icons.attach_money,
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      'Selling Price *',
                      _priceCtrl,
                      Icons.sell,
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      'Stock',
                      _stockCtrl,
                      Icons.inventory,
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      'Low Stock Alert',
                      _thresholdCtrl,
                      Icons.warning,
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(
                'Description',
                _descCtrl,
                Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B35),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 5,
                  ),
                  child:
                      _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                            'Save Product',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController ctrl,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: TextFormField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFFFF6B35)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.transparent,
        ),
        validator:
            (v) =>
                (label.contains('*') && (v == null || v.trim().isEmpty))
                    ? 'Required'
                    : null,
      ),
    );
  }

  ImageProvider _getImageProvider() {
    if (_imagePath == null) return const AssetImage('assets/default_bag.png');
    if (_imagePath!.startsWith('http')) return NetworkImage(_imagePath!);
    return FileImage(File(_imagePath!));
  }
}
