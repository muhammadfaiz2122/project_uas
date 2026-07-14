import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class ClsDatabaseService {
  static Database? _database;
  static const String _dbName = 'makeup_store.db';
  static const String _tableName = 'cart_items';
  static const String _localProductsTable = 'local_products';
  static const int _dbVersion = 2;

  // Singleton pattern untuk database
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Inisialisasi database
  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Membuat tabel saat database pertama kali dibuat
  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        title TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        thumbnail TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_localProductsTable (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        discountPercentage REAL NOT NULL,
        rating REAL NOT NULL,
        stock INTEGER NOT NULL,
        brand TEXT NOT NULL,
        category TEXT NOT NULL,
        thumbnail TEXT NOT NULL,
        images TEXT NOT NULL
      )
    ''');
  }

  // Menangani update versi database (migrasi dari versi 1 ke 2)
  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE $_localProductsTable (
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          price REAL NOT NULL,
          discountPercentage REAL NOT NULL,
          rating REAL NOT NULL,
          stock INTEGER NOT NULL,
          brand TEXT NOT NULL,
          category TEXT NOT NULL,
          thumbnail TEXT NOT NULL,
          images TEXT NOT NULL
        )
      ''');
    }
  }

  // CREATE - Menambahkan item ke keranjang
  static Future<int> Fung_insertCartItem(M_CartItem item) async {
    final db = await database;

    // Cek apakah produk sudah ada di keranjang
    final existing = await db.query(
      _tableName,
      where: 'productId = ?',
      whereArgs: [item.productId],
    );

    if (existing.isNotEmpty) {
      // Jika sudah ada, update quantity
      final existingItem = M_CartItem.fromMap(existing.first);
      return await db.update(
        _tableName,
        {'quantity': existingItem.quantity + item.quantity},
        where: 'productId = ?',
        whereArgs: [item.productId],
      );
    }

    return await db.insert(_tableName, item.toMap());
  }

  // READ - Mengambil semua item keranjang
  static Future<List<M_CartItem>> Fung_getCartItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return M_CartItem.fromMap(maps[i]);
    });
  }

  // READ - Mengambil satu item berdasarkan ID
  static Future<M_CartItem?> Fung_getCartItemById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return M_CartItem.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE - Mengupdate quantity item keranjang
  static Future<int> Fung_updateCartItem(int id, int quantity) async {
    final db = await database;
    return await db.update(
      _tableName,
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE - Menghapus item dari keranjang
  static Future<int> Fung_deleteCartItem(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE ALL - Mengosongkan keranjang
  static Future<int> Fung_clearCart() async {
    final db = await database;
    return await db.delete(_tableName);
  }

  // COUNT - Menghitung jumlah item di keranjang
  static Future<int> Fung_getCartItemCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(quantity) as total FROM $_tableName',
    );
    final total = result.first['total'];
    return total != null ? total as int : 0;
  }

  // ======= LOKAL PRODUK (HYBRID) =======

  // CREATE - Menyimpan produk buatan user ke SQLite
  static Future<int> Fung_insertLocalProduct(M_Product product) async {
    final db = await database;
    final map = product.toJson();
    map['images'] = json.encode(product.images); // Convert List to String for SQLite

    return await db.insert(
      _localProductsTable, 
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ - Membaca semua produk buatan user dari SQLite
  static Future<List<M_Product>> Fung_getLocalProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _localProductsTable,
      orderBy: 'id DESC', // Terbaru di atas
    );

    return List.generate(maps.length, (i) {
      final map = Map<String, dynamic>.from(maps[i]);
      map['images'] = json.decode(map['images'] as String);
      return M_Product.fromJson(map);
    });
  }

  // DELETE - Menghapus produk buatan user dari SQLite
  static Future<int> Fung_deleteLocalProduct(int id) async {
    final db = await database;
    return await db.delete(
      _localProductsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
