
class OrderRecord {
  final int? id;
  final int orderNumber;
  final String summary;
  final double total;
  final String date;

  const OrderRecord({
    this.id,
    required this.orderNumber,
    required this.summary,
    required this.total,
    required this.date,
  });

  Map<String, Object?> toMap() {
    final Map<String, Object?> data = {
      'order_number': orderNumber,
      'summary': summary,
      'total': total,
      'date': date,
    };

    if (id != null) {
      data['id'] = id;
    }

    return data;
  }

  factory OrderRecord.fromMap(Map<String, Object?> map) {
    return OrderRecord(
      id: map['id'] as int?,
      orderNumber: map['order_number'] as int,
      summary: map['summary'] as String,
      total: (map['total'] as num).toDouble(),
      date: map['date'] as String,
    );
  }
}

