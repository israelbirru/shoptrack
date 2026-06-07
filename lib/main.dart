import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoptrack/screens/seller_home.dart';
import 'database/database_helper.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/owner/owner_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _seedDatabase();
  runApp(const BagTrackApp());
}

Future<void> _seedDatabase() async {
  final db = DatabaseHelper();
  final database = await db.database;

  final userCount = await database.rawQuery(
    'SELECT COUNT(*) as count FROM users',
  );
  if ((userCount.first['count'] as int) == 0) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await database.insert('users', {
      'id': 'user_001',
      'email': 'owner@bagtrack.com',
      'full_name': 'Sarah Johnson',
      'role': 'owner',
      'phone': '1234567890',
      'password': 'admin123',
      'is_active': 1,
      'created_at': now,
      'last_login': now,
    });

    await database.insert('users', {
      'id': 'user_002',
      'email': 'mike@bagtrack.com',
      'full_name': 'Mike Chen',
      'role': 'salesperson',
      'phone': '1234567891',
      'password': 'seller123',
      'is_active': 1,
      'created_at': now,
      'last_login': now,
    });

    await database.insert('users', {
      'id': 'user_003',
      'email': 'lisa@bagtrack.com',
      'full_name': 'Lisa Rodriguez',
      'role': 'salesperson',
      'phone': '1234567892',
      'password': 'seller123',
      'is_active': 1,
      'created_at': now,
      'last_login': now,
    });

    final products = [
      {
        'id': 'prod_001',
        'sku': 'BAG-LT-001',
        'name': 'Leather Tote - Black',
        'category': 'Tote',
        'cost_price': 45,
        'selling_price': 89,
        'stock': 12,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=400',
        'description': 'Genuine leather tote bag with gold hardware',
      },
      {
        'id': 'prod_002',
        'sku': 'BAG-LT-002',
        'name': 'Leather Tote - Tan',
        'category': 'Tote',
        'cost_price': 45,
        'selling_price': 89,
        'stock': 3,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=400',
        'description': 'Warm tan leather tote',
      },
      {
        'id': 'prod_003',
        'sku': 'BAG-CB-001',
        'name': 'Canvas Backpack - Navy',
        'category': 'Backpack',
        'cost_price': 18,
        'selling_price': 39,
        'stock': 25,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400',
        'description': 'Durable canvas backpack',
      },
      {
        'id': 'prod_004',
        'sku': 'BAG-CB-002',
        'name': 'Canvas Backpack - Olive',
        'category': 'Backpack',
        'cost_price': 18,
        'selling_price': 39,
        'stock': 7,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1576871337632-b9aef4c17ab9?w=400',
        'description': 'Olive green backpack',
      },
      {
        'id': 'prod_005',
        'sku': 'BAG-MB-001',
        'name': 'Messenger Bag - Brown',
        'category': 'Messenger',
        'cost_price': 28,
        'selling_price': 59,
        'stock': 0,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1487222477894-8943e31ef7b2?w=400',
        'description': 'Vintage brown messenger bag',
      },
      {
        'id': 'prod_006',
        'sku': 'BAG-MB-002',
        'name': 'Messenger Bag - Black',
        'category': 'Messenger',
        'cost_price': 28,
        'selling_price': 59,
        'stock': 2,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1491637639811-60e2756cc1c7?w=400',
        'description': 'Sleek black messenger bag',
      },
      {
        'id': 'prod_007',
        'sku': 'BAG-CT-001',
        'name': 'Crossbody - Mint',
        'category': 'Crossbody',
        'cost_price': 12,
        'selling_price': 29,
        'stock': 18,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=400',
        'description': 'Mint crossbody bag',
      },
      {
        'id': 'prod_008',
        'sku': 'BAG-CT-002',
        'name': 'Crossbody - Blush',
        'category': 'Crossbody',
        'cost_price': 12,
        'selling_price': 29,
        'stock': 4,
        'low_stock_threshold': 5,
        'image_url':
            'https://images.unsplash.com/photo-1591561954555-6c0c9b9919b1?w=400',
        'description': 'Blush crossbody bag',
      },
      {
        'id': 'prod_009',
        'sku': 'BAG-WL-001',
        'name': 'Weekender Duffel - Charcoal',
        'category': 'Duffel',
        'cost_price': 35,
        'selling_price': 75,
        'stock': 9,
        'low_stock_threshold': 3,
        'image_url':
            'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400',
        'description': 'Spacious weekend duffel',
      },
      {
        'id': 'prod_010',
        'sku': 'BAG-CL-001',
        'name': 'Clutch - Gold',
        'category': 'Clutch',
        'cost_price': 15,
        'selling_price': 34,
        'stock': 6,
        'low_stock_threshold': 3,
        'image_url':
            'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=400',
        'description': 'Evening clutch',
      },
    ];

    for (final p in products) {
      await database.insert('products', {
        ...p,
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });
    }
  }
}

class BagTrackApp extends StatelessWidget {
  const BagTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp(
        title: 'BagTrack',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFFFF6B35),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF6B35),
            primary: const Color(0xFFFF6B35),
            secondary: const Color(0xFFFF8C5A),
          ),
          useMaterial3: true,
          fontFamily: 'Poppins',
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (!auth.isLoggedIn) return const LoginScreen();
            return auth.isOwner ? const OwnerHome() : const SellerHome();
          },
        ),
      ),
    );
  }
}
