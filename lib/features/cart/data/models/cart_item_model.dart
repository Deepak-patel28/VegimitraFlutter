class CartItemModel {
  final int productId;
  final String name;
  final String? imageUrl;
  final String unitName;
  final double sellingPrice;
  final double quantity;

  CartItemModel({
    required this.productId,
    required this.name,
    this.imageUrl,
    required this.unitName,
    required this.sellingPrice,
    this.quantity = 1.0,
  });

  // Total price for this item
  double get totalPrice => sellingPrice * quantity;

  // Quantity display (e.g. 250 g, 500 g, 1 kg)
  String get displayQuantity {
    final unit = unitName.toLowerCase().trim();

    if (unit == 'kg' || unit == 'kilogram' || unit == 'kilograms') {
      if (quantity < 1) {
        return '${(quantity * 1000).round()} g';
      }

      return '${quantity.toStringAsFixed(quantity % 1 == 0 ? 0 : 2)} kg';
    }

    if (unit == 'g' || unit == 'gram' || unit == 'grams') {
      return '${quantity.round()} g';
    }

    return '${quantity.toStringAsFixed(quantity % 1 == 0 ? 0 : 2)} $unitName';
  }

  // Quantity increment
  double get quantityIncrement {
    final unit = unitName.toLowerCase().trim();

    if (unit == 'kg' || unit == 'kilogram' || unit == 'kilograms') {
      return 0.25;
    }

    if (unit == 'g' || unit == 'gram' || unit == 'grams') {
      return 250;
    }

    return 1.0;
  }

  CartItemModel copyWith({double? quantity}) {
    return CartItemModel(
      productId: productId,
      name: name,
      imageUrl: imageUrl,
      unitName: unitName,
      sellingPrice: sellingPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
