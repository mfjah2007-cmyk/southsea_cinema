import 'package:path/path.dart';
import 'package:southsea_cinema/models/order_record.dart';
import 'package:southsea_cinema/models/order_item.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase._internal();

  static final CinemaDatabase instance = CinemaDatabase._internal();

  static Database? _database;

  void setDatabase(Database? db) {
    _database = db;
  }

  Future<Database> get database async {
    final Database? cachedDatabase = _database;

    if (cachedDatabase != null) {
      return cachedDatabase;
    }

    final Database db = await _initDB('cinema_data.db');
    _database = db;
    return db;
  }

  Future<Database> _initDB(String filePath) async {
    final String dbPath = await getDatabasesPath();
    final String pathName = join(dbPath, filePath);

    return await openDatabase(
      pathName,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createOrderItemsTable(db);
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await _createOrderItemsTable(db);
  }

  Future<void> _createOrderItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        movie_id TEXT NOT NULL,
        movie_title TEXT NOT NULL,
        ticket_price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> insertOrder(OrderRecord order) async {
    final Database db = await database;

    return await db.insert(
      'orders',
      order.toMap(),
    );
  }

  Future<List<OrderRecord>> getOrders() async {
    final Database db = await database;

    final List<Map<String, Object?>> maps = await db.query(
      'orders',
      orderBy: 'order_number DESC',
    );

    return maps.map((map) => OrderRecord.fromMap(map)).toList();
  }

  Future<int> getNextOrderNumber() async {
    final Database db = await database;

    final List<Map<String, Object?>> result = await db.rawQuery(
      'SELECT MAX(order_number) AS max_order_number FROM orders',
    );

    final int? maxOrderNumber = result.first['max_order_number'] as int?;

    return (maxOrderNumber ?? 0) + 1;
  }

  Future<int> insertOrderItem(OrderItem item) async {
    final Database db = await database;

    return await db.insert(
      'order_items',
      item.toMap(),
    );
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final Database db = await database;

    final List<Map<String, Object?>> maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );

    return maps.map((map) => OrderItem.fromMap(map)).toList();
  }
}
