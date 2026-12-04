
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/database/cinema_database.dart';
import 'package:southsea_cinema/models/order_record.dart';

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
        version: 1,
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
}
