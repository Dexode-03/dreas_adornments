class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.instagram = '',
    this.notes = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final String phone;
  final String instagram;
  final String notes;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'instagram': instagram,
        'notes': notes,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String? ?? '',
      instagram: map['instagram'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? instagram,
    String? notes,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      instagram: instagram ?? this.instagram,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
