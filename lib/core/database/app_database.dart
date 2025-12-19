import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/product.dart';
import '../../domain/entities/user.dart';
import '../utils/password_hasher.dart';

class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;

  static const _dbName = 'fashion_on_the_way.db';
  static const _dbVersion = 3;
  static const userTable = 'users';
  static const productTable = 'products';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    _database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createUserTable(db);
    await _createProductTable(db);
    await _seedInitialUsers(db);
    await _seedInitialProducts(db);
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createProductTable(db);
      await _seedInitialProducts(db);
    }
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS $userTable');
      await _createUserTable(db);
      await _seedInitialUsers(db);
    }
  }

  Future<void> _createUserTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $userTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        address TEXT
      )
    ''');
  }

  Future<void> _createProductTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $productTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        imageUrl TEXT,
        category TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedInitialUsers(Database db) async {
    final adminPassword = PasswordHasher.hash('admin123');
    final userPassword = PasswordHasher.hash('user123');

    await db.insert(userTable, {
      'username': 'admin',
      'name': 'Admin',
      'email': 'admin@example.com',
      'password': adminPassword,
      'role': 'admin',
      'phone': '081234567890',
      'address': 'Jakarta',
    });

    await db.insert(userTable, {
      'username': 'userdemo',
      'name': 'John Doe',
      'email': 'user@example.com',
      'password': userPassword,
      'role': 'user',
      'phone': '081234567891',
      'address': 'Bandung',
    });
  }

  Future<void> _seedInitialProducts(Database db) async {
    final products = [
      Product(
        id: 'prd-1',
        name: 'T-Shirt Casual Premium',
        description: 'Kaos katun premium yang lembut dan nyaman dipakai seharian.',
        price: 199000,
        stock: 80,
        imageUrl: 'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c',
        category: 'Pakaian',
      ),
      Product(
        id: 'prd-2',
        name: 'Jeans Slim Fit',
        description: 'Celana jeans slim fit dengan bahan stretch berkualitas.',
        price: 599000,
        stock: 45,
        imageUrl: 'https://images.unsplash.com/photo-1503341455253-b2e723bb3dbb',
        category: 'Pakaian',
      ),
      Product(
        id: 'prd-3',
        name: 'Sneakers Sport',
        description: 'Sepatu sneakers ringan untuk aktivitas olahraga dan kasual.',
        price: 749000,
        stock: 35,
        imageUrl: 'https://images.unsplash.com/photo-1475180098004-ca77a66827be',
        category: 'Sepatu',
      ),
      Product(
        id: 'prd-4',
        name: 'Jaket Denim Oversized',
        description: 'Jaket denim unisex dengan potongan oversized kekinian.',
        price: 899000,
        stock: 28,
        imageUrl: 'https://images.unsplash.com/photo-1495107334309-fcf20504a5ab',
        category: 'Outerwear',
      ),
      Product(
        id: 'prd-5',
        name: 'Dress Floral Summer',
        description: 'Dress motif floral dengan bahan chiffon adem.',
        price: 659000,
        stock: 22,
        imageUrl: 'https://images.unsplash.com/photo-1503342250614-ca4407868a5b',
        category: 'Pakaian',
      ),
      Product(
        id: 'prd-6',
        name: 'Tas Ransel Kulit',
        description: 'Tas ransel kulit sintetis dengan banyak kompartemen.',
        price: 549000,
        stock: 40,
        imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab',
        category: 'Aksesoris',
      ),
    ];

    for (final product in products) {
      await db.insert(
        productTable,
        product.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      userTable,
      where: 'email = ?',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (result.isEmpty) {
      return null;
    }
    return User.fromJson(result.first);
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final result = await db.query(userTable);
    return result.map(User.fromJson).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    final data = user.toJson();
    data.remove('password'); // password tidak otomatis diperbarui di sini
    return db.update(
      userTable,
      data,
      where: 'id = ?',
      whereArgs: [int.tryParse(user.id) ?? -1],
    );
  }

  Future<User> insertUser(User user) async {
    final db = await database;
    final data = Map<String, dynamic>.from(user.toJson());
    data.remove('id');
    final id = await db.insert(userTable, data);
    return user.copyWith(id: id.toString());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final products = await db.query(
      productTable,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return products.map(Product.fromJson).toList();
  }

  Future<Product?> getProductById(String id) async {
    final db = await database;
    final result = await db.query(
      productTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Product.fromJson(result.first);
  }

  Future<int> upsertProduct(Product product) async {
    final db = await database;
    return db.insert(
      productTable,
      product.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteProduct(String id) async {
    final db = await database;
    return db.delete(
      productTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return db.update(
      productTable,
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> updateProductStock(String id, int newStock) async {
    final db = await database;
    return db.update(
      productTable,
      {'stock': newStock},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

