import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/cart_item_model.dart';

class CartNotifier extends Notifier<List<CartItemModel>> {
  @override
  List<CartItemModel> build() => [];

  // Add product to cart
  void addToCart({
    required int productId,
    required String name,
    String? imageUrl,
    required String unitName,
    required double sellingPrice,
    double quantity = 1.0,
  }) {
    final existingIndex = state.indexWhere(
      (item) => item.productId == productId,
    );

    if (existingIndex != -1) {
      final updatedItems = [...state];

      updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
        quantity: updatedItems[existingIndex].quantity + quantity,
      );

      state = updatedItems;
    } else {
      state = [
        ...state,
        CartItemModel(
          productId: productId,
          name: name,
          imageUrl: imageUrl,
          unitName: unitName,
          sellingPrice: sellingPrice,
          quantity: quantity,
        ),
      ];
    }
  }

  // Increase quantity
  void increaseQuantity(int productId) {
    state = state.map((item) {
      if (item.productId == productId) {
        return item.copyWith(quantity: item.quantity + item.quantityIncrement);
      }

      return item;
    }).toList();
  }

  // Decrease quantity
  void decreaseQuantity(int productId) {
    state = state
        .map((item) {
          if (item.productId == productId) {
            final newQuantity = item.quantity - item.quantityIncrement;

            return item.copyWith(quantity: newQuantity);
          }

          return item;
        })
        .where((item) => item.quantity > 0)
        .toList();
  }

  // Remove product completely
  void removeFromCart(int productId) {
    state = state.where((item) => item.productId != productId).toList();
  }

  // Clear entire cart
  void clearCart() {
    state = [];
  }

  // Total distinct products
  int get cartItemCount => state.length;

  // Total cart price
  double get cartTotal {
    return state.fold(0.0, (total, item) => total + item.totalPrice);
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(
  CartNotifier.new,
);
