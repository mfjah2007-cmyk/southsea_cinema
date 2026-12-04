import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_database.dart';
import 'package:southsea_cinema/models/order_record.dart';
import 'package:southsea_cinema/models/order_item.dart';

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

  Future<List<OrderItem>> _getItems(int orderId) {
    return CinemaDatabase.instance.getOrderItems(orderId);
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
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.orderNumber}',
                          style: const TextStyle(
                            color: cinemaFontWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.date,
                          style: const TextStyle(color: cinemaFontWhite),
                        ),
                        const SizedBox(height: 8),
                        FutureBuilder<List<OrderItem>>(
                          future: _getItems(order.id!),
                          builder: (context, itemSnapshot) {
                            if (itemSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircularProgressIndicator();
                            }

                            if (itemSnapshot.hasError) {
                              return const Text(
                                'Unable to load movie details.',
                                style: TextStyle(color: cinemaFontWhite),
                              );
                            }

                            final items = itemSnapshot.data ?? [];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (OrderItem item in items)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      '${item.movieTitle} x ${item.quantity} - £${item.ticketPrice.toStringAsFixed(2)} each',
                                      style: const TextStyle(
                                        color: cinemaFontWhite,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.summary,
                          style: const TextStyle(color: cinemaFontWhite),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Total: £${order.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: cinemaBrand,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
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