import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';

class CartRepository {
  static const String _dbName = 'cart.db';
  static const String _tableName = 'cart_items';
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            userId TEXT,
            id TEXT,
            title TEXT,
            price REAL,
            image TEXT,
            quantity INTEGER,
            PRIMARY KEY (userId, id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Upgrade schema by dropping the old version 1 table and recreating with composite key
          await db.execute('DROP TABLE IF EXISTS $_tableName');
          await db.execute('''
            CREATE TABLE $_tableName (
              userId TEXT,
              id TEXT,
              title TEXT,
              price REAL,
              image TEXT,
              quantity INTEGER,
              PRIMARY KEY (userId, id)
            )
          ''');
        }
      },
    );
  }

  Future<void> addItem(String userId, Product product, int quantity) async {
    final db = await database;
    await db.insert(
      _tableName,
      {
        'userId': userId,
        'id': product.id,
        'title': product.name,
        'price': product.price,
        'image': product.imageUrl,
        'quantity': quantity,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateQuantity(String userId, String productId, int quantity) async {
    final db = await database;
    await db.update(
      _tableName,
      {'quantity': quantity},
      where: 'userId = ? AND id = ?',
      whereArgs: [userId, productId],
    );
  }

  Future<void> removeItem(String userId, String productId) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'userId = ? AND id = ?',
      whereArgs: [userId, productId],
    );
  }

  Future<void> clearCart(String userId) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  Future<List<CartItem>> getItems(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'userId = ?',
      whereArgs: [userId],
    );

    return List.generate(maps.length, (i) {
      final p = Product(
        id: maps[i]['id'] as String,
        name: maps[i]['title'] as String,
        category: '', // Not needed for cart display
        description: '', // Not needed for cart display
        price: maps[i]['price'] as double,
        imageUrl: maps[i]['image'] as String,
      );
      return CartItem(product: p, quantity: maps[i]['quantity'] as int);
    });
  }
}
