enum ProductCategory {
  bracelet,
  keychain,
  bouquet;

  String get label {
    switch (this) {
      case ProductCategory.bracelet:
        return 'Bracelets';
      case ProductCategory.keychain:
        return 'Keychains';
      case ProductCategory.bouquet:
        return 'Bouquets';
    }
  }

  static ProductCategory fromString(String value) {
    return ProductCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => ProductCategory.bracelet,
    );
  }
}
