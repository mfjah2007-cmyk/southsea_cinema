
import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_database.dart';
import 'package:southsea_cinema/models/order_record.dart';

class OrderHistoryView extends StatefulWidget {
  const OrderHistoryView({super.key});

  @override
  State<OrderHistoryView> createState() => _OrderHistoryViewState();
}

class _OrderHistoryViewState extends State<OrderHistoryView> {
  late Future<List<OrderRecord>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = CinemaDatabase.instance.getOrders();
  }

  Future<void> _refreshOrders() async {
    setState(() {
      _orders = CinemaDatabase.instance.getOrders();
    });

    await _orders;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order History',
          style: cinemaHeaderStyle,
        ),
        backgroundColor: cinemaSurface,
        iconTheme: const IconThemeData(color: cinemaBrand),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshOrders,
        child: FutureBuilder<List<OrderRecord>>(
          future: _orders,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Unable to load order history.',
                  style: TextStyle(color: cinemaFontWhite),
                ),
              );
            }

            final orders = snapshot.data ?? [];

            if (orders.isEmpty) {
              return const Center(
                child: Text(
                  'No previous orders found.',
                  style: TextStyle(color: cinemaFontWhite),
                ),
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Card(
                  color: cinemaSurface,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      'Order #${order.orderNumber}',
                      style: const TextStyle(
                        color: cinemaFontWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${order.summary}\n${order.date}',
                        style: const TextStyle(
                          color: cinemaFontWhite,
                        ),
                      ),
                    ),
                    trailing: Text(
                      '£${order.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: cinemaBrand,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
