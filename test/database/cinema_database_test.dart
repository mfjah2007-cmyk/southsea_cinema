import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/database/cinema_database.dart';
import 'package:southsea_cinema/models/order_record.dart';
import 'package:southsea_cinema/models/order_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CinemaDatabase cinemaDatabase;
  late Database testDatabase;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    testDatabase = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE orders (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_number INTEGER NOT NULL,
              summary TEXT NOT NULL,
              total REAL NOT NULL,
              date TEXT NOT NULL
            )
          ''');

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
        },
      ),
    );

    cinemaDatabase = CinemaDatabase.instance;
    cinemaDatabase.setDatabase(testDatabase);
  });

  tearDown(() async {
    await testDatabase.close();
    cinemaDatabase.setDatabase(null);
  });

  test('insertOrder saves an order', () async {
    final order = OrderRecord(
      orderNumber: 1,
      summary: 'The Maze Runner x 2',
      total: 15.00,
      date: '2026-12-04',
    );

    final id = await cinemaDatabase.insertOrder(order);

    expect(id, 1);
  });

  test('getOrders retrieves saved orders', () async {
    final order = OrderRecord(
      orderNumber: 1,
      summary: 'The Maze Runner x 2',
      total: 15.00,
      date: '2026-12-04',
    );

    await cinemaDatabase.insertOrder(order);

    final orders = await cinemaDatabase.getOrders();

    expect(orders.length, 1);
    expect(orders.first.summary, 'The Maze Runner x 2');
  });

  test('getNextOrderNumber returns the next number', () async {
    final order = OrderRecord(
      orderNumber: 1,
      summary: 'The Maze Runner x 2',
      total: 15.00,
      date: '2026-12-04',
    );

    await cinemaDatabase.insertOrder(order);

    final nextNumber = await cinemaDatabase.getNextOrderNumber();

    expect(nextNumber, 2);
  });

  test('insertOrderItem saves a movie item', () async {
    final orderId = await cinemaDatabase.insertOrder(
      const OrderRecord(
        orderNumber: 1,
        summary: 'The Maze Runner x 2',
        total: 15.00,
        date: '2026-12-04',
      ),
    );

    final itemId = await cinemaDatabase.insertOrderItem(
      OrderItem(
        orderId: orderId,
        movieId: '1',
        movieTitle: 'The Maze Runner',
        ticketPrice: 7.50,
        quantity: 2,
      ),
    );

    expect(itemId, 1);
  });

  test('getOrderItems retrieves movie items for an order', () async {
    final orderId = await cinemaDatabase.insertOrder(
      const OrderRecord(
        orderNumber: 1,
        summary: 'The Maze Runner x 2',
        total: 15.00,
        date: '2026-12-04',
      ),
    );

    await cinemaDatabase.insertOrderItem(
      OrderItem(
        orderId: orderId,
        movieId: '1',
        movieTitle: 'The Maze Runner',
        ticketPrice: 7.50,
        quantity: 2,
      ),
    );

    final items = await cinemaDatabase.getOrderItems(orderId);

    expect(items.length, 1);
    expect(items.first.movieTitle, 'The Maze Runner');
    expect(items.first.quantity, 2);
  });
}