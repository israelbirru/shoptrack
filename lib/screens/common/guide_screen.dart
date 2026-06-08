import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text(
            'User Guide & Help',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFFF6C37),
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            tabs: [
              Tab(icon: Icon(Icons.storefront_rounded), text: 'Seller Guide'),
              Tab(icon: Icon(Icons.admin_panel_settings_rounded), text: 'Owner/Admin Guide'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _SellerGuideView(),
            _OwnerGuideView(),
          ],
        ),
      ),
    );
  }
}

class _SellerGuideView extends StatelessWidget {
  const _SellerGuideView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('🛍️ Point of Sale (POS)', context),
        _buildGuideCard(
          title: 'Making a Sale',
          description: '1. Browse or use the Search Bar to find products by Name or SKU.\n2. Tap any product to add it to the cart, or use the quick "+" button.\n3. The bottom bar shows total cart items and price. Tap "Checkout" or the Cart Icon to open the Checkout screen.\n4. Increase/decrease item quantities in the checkout screen, or remove items.\n5. Fill in customer Name & Phone (optional), select Payment Method (Cash/Mobile), and tap "Submit Sale" to complete.',
          icon: Icons.shopping_cart_checkout_rounded,
          color: const Color(0xFFFF6C37),
        ),
        _buildGuideCard(
          title: 'Managing Sales History',
          description: 'Go to the "History" tab to view all sales processed by you. You can see transaction details, items sold, payment status, and customers.',
          icon: Icons.history_rounded,
          color: Colors.green,
        ),
        _buildGuideCard(
          title: 'Checking Stock Levels',
          description: 'Go to the "Stock" tab to check real-time stock availability. Low stock items are highlighted in orange; out-of-stock items in red.',
          icon: Icons.inventory_rounded,
          color: Colors.blue,
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('👤 Profile & Account', context),
        _buildGuideCard(
          title: 'Updating Profile',
          description: 'Go to the "Profile" tab to view your credentials, change/update your phone number, or logout securely.',
          icon: Icons.account_circle_rounded,
          color: Colors.purple,
        ),
      ],
    );
  }
}

class _OwnerGuideView extends StatelessWidget {
  const _OwnerGuideView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('📊 Dashboard & Insights', context),
        _buildGuideCard(
          title: 'Key Analytics',
          description: '1. Total Sales: Shows total revenue made in Birr.\n2. Product Count: Shows the number of unique product items.\n3. Active Sellers: Tracks registered sellers currently using the system.\n4. Low Stock Alerts: Alerts you to products that require reordering.',
          icon: Icons.analytics_rounded,
          color: Colors.blue,
        ),
        _buildGuideCard(
          title: 'Quick Actions',
          description: 'Use the floating action buttons to perform operations like adding products, starting a POS transaction, or adding new users directly.',
          icon: Icons.bolt_rounded,
          color: Colors.amber.shade800,
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('📦 Inventory Management', context),
        _buildGuideCard(
          title: 'Adding & Editing Products',
          description: '1. In "Inventory" screen, tap the bottom "+" button to add a new product with Name, SKU, Category, Cost/Selling Prices, and Stock levels.\n2. Tap the "Edit" pencil icon on any product card to modify details.\n3. Tap the "Delete" trash icon to remove products permanently.\n4. Use filters to view only Low Stock, Out of Stock, or specific Categories.',
          icon: Icons.inventory_2_rounded,
          color: const Color(0xFFFF6C37),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('👥 User & System Management', context),
        _buildGuideCard(
          title: 'Managing Sellers',
          description: '1. In the "Users" screen, view all current accounts.\n2. Tap the floating "+" button to add a new seller account with login username, full name, phone number, and password.\n3. Deactivate or Activate accounts using the toggle switches next to each user.',
          icon: Icons.people_rounded,
          color: Colors.teal,
        ),
        _buildGuideCard(
          title: 'Settings & Database Tools',
          description: 'In the "Settings" tab, you can reset the entire database to original demo data, view system properties, or log out.',
          icon: Icons.settings_rounded,
          color: Colors.grey.shade700,
        ),
      ],
    );
  }
}

Widget _buildSectionHeader(String title, BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 12, top: 8),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade800,
      ),
    ),
  );
}

Widget _buildGuideCard({
  required String title,
  required String description,
  required IconData icon,
  required Color color,
}) {
  return Card(
    elevation: 2,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
