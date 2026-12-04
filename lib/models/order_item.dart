class OrderItem {
  final int? id;
  final int orderId;
  final String movieId;
  final String movieTitle;
  final double ticketPrice;
  final int quantity;

  const OrderItem({
    this.id,
    required this.orderId,
    required this.movieId,
    required this.movieTitle,
    required this.ticketPrice,
    required this.quantity,
  });

  Map<String, Object?> toMap() {
    final Map<String, Object?> data = {
      'order_id': orderId,
      'movie_id': movieId,
      'movie_title': movieTitle,
      'ticket_price': ticketPrice,
      'quantity': quantity,
    };

    if (id != null) {
      data['id'] = id;
    }

    return data;
  }

  factory OrderItem.fromMap(Map<String, Object?> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      movieId: map['movie_id'] as String,
      movieTitle: map['movie_title'] as String,
      ticketPrice: (map['ticket_price'] as num).toDouble(),
      quantity: map['quantity'] as int,
    );
  }
}