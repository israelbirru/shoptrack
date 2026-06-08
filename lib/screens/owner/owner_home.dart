import 'package:flutter/material.dart';
import '../../database/database_helper.dart'; // ADD THIS
import '../../models/model.dart'; // ADD THIS
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'sales_history_screen.dart';
import 'user_management_screen.dart';
import 'more_screen.dart';
import '../seller/seller_home.dart';
import 'product_form_screen.dart';

class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key});

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardScreen(),
    InventoryScreen(),
    SalesHistoryScreen(),
    UserManagementScreen(),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      floatingActionButton:
          _currentIndex != 4
              ? Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton(
                    heroTag: 'sale',
                    onPressed:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SellerHome()),
                        ),
                    backgroundColor: Colors.green,
                    child: const Icon(Icons.point_of_sale),
                  ),
                  const SizedBox(height: 16),
                  if (_currentIndex == 1)
                    FloatingActionButton(
                      heroTag: 'product',
                      onPressed:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProductFormScreen(),
                            ),
                          ).then((_) => setState(() {})),
                      backgroundColor: const Color(0xFFFF6C37),
                      child: const Icon(Icons.add),
                    ),
                  if (_currentIndex == 3)
                    FloatingActionButton(
                      heroTag: 'user',
                      onPressed: () => _showAddUserDialog(),
                      backgroundColor: Colors.blue,
                      child: const Icon(Icons.person_add),
                    ),
                ],
              )
              : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFFF6C37),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_rounded),
              label: 'Inventory',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Sales',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_rounded),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }

  void _showAddUserDialog() {
    final usernameCtrl = TextEditingController();
    final fullNameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Add New User'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fullNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Phone (e.g. 0911223344)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (usernameCtrl.text.isEmpty ||
                      passwordCtrl.text.isEmpty ||
                      fullNameCtrl.text.isEmpty) {
                    return;
                  }

                  final db = DatabaseHelper();
                  final user = User(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    username: usernameCtrl.text.trim(),
                    fullName: fullNameCtrl.text.trim(),
                    role: 'seller',
                    phone: phoneCtrl.text.trim(),
                    password: passwordCtrl.text,
                    isActive: true,
                    createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                  );
                  await db.insertUser(user);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6C37),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Add User'),
              ),
            ],
          ),
    );
  }
}
