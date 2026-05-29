import 'product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.stock,
    this.imageUrl = '',
    this.lowStockThreshold = 3,
    this.tags = const [],
  });

  final String id;
  final String name;
  final ProductCategory category;
  final double price;
  final String description;
  final String imageUrl;
  final int stock;
  final int lowStockThreshold;
  final List<String> tags;

  bool get isLowStock => stock <= lowStockThreshold;
  bool get isOutOfStock => stock <= 0;

  Product copyWith({
    String? id,
    String? name,
    ProductCategory? category,
    double? price,
    String? description,
    String? imageUrl,
    int? stock,
    int? lowStockThreshold,
    List<String>? tags,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category.name,
        'price': price,
        'description': description,
        'imageUrl': imageUrl,
        'stock': stock,
        'lowStockThreshold': lowStockThreshold,
        'tags': tags.join(','),
      };

  factory Product.fromMap(Map<String, dynamic> map) {
    final tagsRaw = map['tags'] as String? ?? '';
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      category: ProductCategory.fromString(map['category'] as String),
      price: (map['price'] as num).toDouble(),
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      stock: map['stock'] as int? ?? 0,
      lowStockThreshold: map['lowStockThreshold'] as int? ?? 3,
      tags: tagsRaw.isEmpty
          ? []
          : tagsRaw.split(',').where((t) => t.isNotEmpty).toList(),
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final tags = json['tags'];
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: ProductCategory.fromString(json['category'] as String),
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      stock: json['stock'] as int? ?? 0,
      lowStockThreshold: json['lowStockThreshold'] as int? ?? 3,
      tags: tags is List ? tags.cast<String>() : [],
    );
  }
}
