import 'order_line.dart';
import 'order_status.dart';

class BusinessOrder {
  const BusinessOrder({
    required this.id,
    required this.customerId,
    required this.lines,
    required this.status,
    required this.createdAt,
    this.notes = '',
    this.deliveryNotes = '',
  });

  final String id;
  final String? customerId;
  final List<OrderLine> lines;
  final OrderStatus status;
  final DateTime createdAt;
  final String notes;
  final String deliveryNotes;

  double get total => lines.fold(0, (sum, line) => sum + line.subtotal);

  Map<String, dynamic> toMap() => {
        'id': id,
        'customerId': customerId,
        'lines': lines.map((l) => l.toMap()).toList(),
        'status': status.name,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'notes': notes,
        'deliveryNotes': deliveryNotes,
      };

  factory BusinessOrder.fromMap(Map<String, dynamic> map) {
    final rawLines = map['lines'] as List<dynamic>? ?? [];
    return BusinessOrder(
      id: map['id'] as String,
      customerId: map['customerId'] as String?,
      lines: rawLines
          .map((l) => OrderLine.fromMap(Map<String, dynamic>.from(l as Map)))
          .toList(),
      status: OrderStatus.fromString(map['status'] as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      notes: map['notes'] as String? ?? '',
      deliveryNotes: map['deliveryNotes'] as String? ?? '',
    );
  }

  BusinessOrder copyWith({
    String? id,
    String? customerId,
    List<OrderLine>? lines,
    OrderStatus? status,
    DateTime? createdAt,
    String? notes,
    String? deliveryNotes,
  }) {
    return BusinessOrder(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      lines: lines ?? this.lines,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
    );
  }
}
