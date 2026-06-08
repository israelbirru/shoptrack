import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'bagtrack.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL UNIQUE,
        full_name TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        password TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        last_login INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id TEXT PRIMARY KEY,
        sku TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        cost_price REAL NOT NULL,
        selling_price REAL NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        low_stock_threshold INTEGER NOT NULL DEFAULT 5,
        image_url TEXT,
        description TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id TEXT PRIMARY KEY,
        transaction_id TEXT NOT NULL UNIQUE,
        salesperson_id TEXT NOT NULL,
        customer_name TEXT,
        customer_phone TEXT,
        payment_method TEXT NOT NULL,
        total_amount REAL NOT NULL,
        notes TEXT,
        synced INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        id TEXT PRIMARY KEY,
        sale_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price_at_sale REAL NOT NULL,
        discount_type TEXT NOT NULL DEFAULT 'none',
        discount_value REAL NOT NULL DEFAULT 0,
        subtotal REAL NOT NULL,
        total REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS stock_adjustments (
        id TEXT PRIMARY KEY,
        product_id TEXT NOT NULL,
        quantity_change INTEGER NOT NULL,
        previous_stock INTEGER NOT NULL,
        new_stock INTEGER NOT NULL,
        reason TEXT NOT NULL,
        notes TEXT,
        user_id TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
  }

  // ============ USER OPERATIONS ============
  Future<User?> login(String username, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'username = ? AND password = ? AND is_active = 1',
      whereArgs: [username.trim(), password],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<void> updateLastLogin(String userId, int timestamp) async {
    final db = await database;
    await db.update(
      'users',
      {'last_login': timestamp},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final maps = await db.query('users', orderBy: 'created_at DESC');
    return maps.map((m) => User.fromMap(m)).toList();
  }

  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateUser(User user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ============ PRODUCT OPERATIONS ============
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'created_at DESC');
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  Future<void> insertProduct(Product product) async {
    final db = await database;
    await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProduct(Product product) async {
    final db = await database;
    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ============ SALE OPERATIONS ============
  Future<List<Sale>> getAllSales() async {
    final db = await database;
    final maps = await db.query('sales', orderBy: 'created_at DESC');
    return maps.map((m) => Sale.fromMap(m)).toList();
  }

  Future<List<Map<String, dynamic>>> getSalesWithDetails() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT s.*, u.full_name as seller_name
      FROM sales s
      LEFT JOIN users u ON s.salesperson_id = u.id
      ORDER BY s.created_at DESC
    ''');
  }

  Future<List<SaleItem>> getSaleItems(String saleId) async {
    final db = await database;
    final maps = await db.query(
      'sale_items',
      where: 'sale_id = ?',
      whereArgs: [saleId],
    );
    return maps.map((m) => SaleItem.fromMap(m)).toList();
  }

  Future<List<Map<String, dynamic>>> getSaleItemsWithProduct(
    String saleId,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT si.*, p.name as product_name, p.sku
      FROM sale_items si
      LEFT JOIN products p ON si.product_id = p.id
      WHERE si.sale_id = ?
    ''',
      [saleId],
    );
  }

  // ============ STOCK ADJUSTMENT OPERATIONS ============
  Future<List<StockAdjustment>> getAllAdjustments() async {
    final db = await database;
    final maps = await db.query(
      'stock_adjustments',
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => StockAdjustment.fromMap(m)).toList();
  }

  Future<void> insertAdjustment(StockAdjustment adj) async {
    final db = await database;
    await db.insert('stock_adjustments', adj.toMap());
  }

  // ============ DASHBOARD STATISTICS ============
  Future<Map<String, dynamic>> getInventorySummary() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT 
        category,
        COUNT(*) as total_items,
        SUM(CASE WHEN stock = 0 THEN 1 ELSE 0 END) as out_of_stock,
        SUM(CASE WHEN stock > 0 AND stock <= low_stock_threshold THEN 1 ELSE 0 END) as low_stock,
        SUM(CASE WHEN stock > low_stock_threshold THEN 1 ELSE 0 END) as in_stock
      FROM products
      WHERE is_active = 1
      GROUP BY category
      ORDER BY category
    ''');
    return {'categoryStats': results};
  }

  Future<Map<String, dynamic>> getSalesStats() async {
    final db = await database;
    final todayStart =
        DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ).millisecondsSinceEpoch ~/
        1000;

    final todaySales = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM sales WHERE created_at >= ?',
      [todayStart],
    );

    final totalProducts = await db.rawQuery(
      'SELECT COUNT(*) as count FROM products',
    );
    final totalUsers = await db.rawQuery('SELECT COUNT(*) as count FROM users');
    final lowStock = await db.rawQuery(
      'SELECT COUNT(*) as count FROM products WHERE stock > 0 AND stock <= low_stock_threshold',
    );

    return {
      'todaySales': todaySales.first['total'] ?? 0,
      'totalProducts': totalProducts.first['count'] ?? 0,
      'totalUsers': totalUsers.first['count'] ?? 0,
      'lowStockCount': lowStock.first['count'] ?? 0,
    };
  }
}
