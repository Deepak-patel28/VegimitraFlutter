import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegimitra_app/core/network/dio_client.dart';
import 'package:vegimitra_app/core/theme/app_colors.dart';
import 'package:vegimitra_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:vegimitra_app/services/account_context_service.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  double _minOrderPrice = 0.0;
  bool _isLoadingMinimum = true;
  String? _minimumError;

  // Convert rupees into paise to avoid floating-point comparison issues.
  int _toPaise(double amount) => (amount * 100).round();

  @override
  void initState() {
    super.initState();
    _loadMinimumOrderPrice();
  }

  Future<void> _loadMinimumOrderPrice() async {
    try {
      final minimum = await AccountContextService.getMinOrderPrice();
      debugPrint('Calling getMinOrderPrice...');
      final price = await AccountContextService.getMinOrderPrice();
      debugPrint('API returned: $price');
      if (!mounted) return;

      setState(() {
        _minOrderPrice = minimum;
        _minimumError = null;
        _isLoadingMinimum = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _minimumError = 'Unable to load minimum order value.';
        _isLoadingMinimum = false;
      });

      debugPrint('Minimum order API error: $e');
    }
  }

  // STRICT RULE: cart total must be GREATER than minimum order.
  bool _isEligible(double cartTotal) {
    return _toPaise(cartTotal) > _toPaise(_minOrderPrice);
  }

  // Calculate the exact amount needed to be greater than the minimum.
  double _remainingAmount(double cartTotal) {
    final totalPaise = _toPaise(cartTotal);
    final minimumPaise = _toPaise(_minOrderPrice);

    if (totalPaise > minimumPaise) return 0;

    final requiredPaise = minimumPaise - totalPaise + 1;

    return requiredPaise / 100;
  }

  void _handleCheckout(double cartTotal) {
    if (_isLoadingMinimum) return;

    if (_minimumError != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to verify minimum order value. Please retry.',
            ),
          ),
        );

      return;
    }

    final totalPaise = _toPaise(cartTotal);
    final minimumPaise = _toPaise(_minOrderPrice);

    // Debugging information
    debugPrint('---------------- CART CHECK ----------------');
    debugPrint('Cart total in rupees: $cartTotal');
    debugPrint('Minimum order in rupees: $_minOrderPrice');
    debugPrint('Cart total in paise: $totalPaise');
    debugPrint('Minimum order in paise: $minimumPaise');
    debugPrint('Eligible: ${totalPaise > minimumPaise}');
    debugPrint('-------------------------------------------');

    if (totalPaise <= minimumPaise) {
      final remainingPaise = minimumPaise - totalPaise + 1;
      final remainingAmount = remainingPaise / 100;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Please add ₹${remainingAmount.toStringAsFixed(2)} more '
              'to proceed. Minimum order is ₹${_minOrderPrice.toStringAsFixed(2)}.',
            ),
            backgroundColor: Colors.orange.shade800,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            margin: const EdgeInsets.all(16),
          ),
        );

      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Minimum order requirement met!')),
      );

    // TODO: Navigate to checkout screen.
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    // Use the provider's total for both the displayed subtotal and validation.
    final cartTotal = cartNotifier.cartTotal;

    final isMinimumReached =
        !_isLoadingMinimum && _minimumError == null && _isEligible(cartTotal);

    final remainingAmount = _remainingAmount(cartTotal);

    final progress = _minOrderPrice <= 0
        ? 1.0
        : (cartTotal / _minOrderPrice).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: cartItems.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.lightGreen),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // PRODUCT IMAGE
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: _buildProductImage(item.imageUrl),
                            ),

                            const SizedBox(width: 12),

                            // PRODUCT DETAILS
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    '₹${item.sellingPrice.toStringAsFixed(2)} / ${item.unitName}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  // QUANTITY CONTROLS
                                  Row(
                                    children: [
                                      _quantityButton(
                                        icon: Icons.remove,
                                        onTap: () {
                                          cartNotifier.decreaseQuantity(
                                            item.productId,
                                          );
                                        },
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(item.displayQuantity),
                                      ),

                                      _quantityButton(
                                        icon: Icons.add,
                                        onTap: () {
                                          cartNotifier.increaseQuantity(
                                            item.productId,
                                          );
                                        },
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  // ITEM TOTAL
                                  Text(
                                    '₹${item.totalPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // REMOVE BUTTON
                            IconButton(
                              onPressed: () {
                                cartNotifier.removeFromCart(item.productId);
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // CART SUMMARY
                _buildCartSummary(
                  cartTotal,
                  isMinimumReached,
                  remainingAmount,
                  progress,
                ),
              ],
            ),
    );
  }

  // EMPTY CART
  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 90,
            color: AppColors.lightGreen,
          ),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add fresh products to get started!',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // CART SUMMARY
  Widget _buildCartSummary(
    double cartTotal,
    bool isMinimumReached,
    double remainingAmount,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.lightGreen)),
      ),
      child: Column(
        children: [
          // MINIMUM ORDER MESSAGE
          if (_isLoadingMinimum)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(),
            )
          else if (_minimumError != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _minimumError!,
                style: TextStyle(color: Colors.red.shade800),
              ),
            )
          else if (_minOrderPrice > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isMinimumReached
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMinimumReached
                        ? 'Minimum order reached!'
                        : 'Minimum order: ₹${_minOrderPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isMinimumReached
                          ? Colors.green.shade800
                          : Colors.orange.shade900,
                    ),
                  ),

                  const SizedBox(height: 8),

                  if (!isMinimumReached)
                    Text(
                      'Add ₹${remainingAmount.toStringAsFixed(2)} more to proceed.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade900,
                      ),
                    )
                  else
                    const Text(
                      'You can proceed to checkout.',
                      style: TextStyle(fontSize: 13),
                    ),

                  const SizedBox(height: 10),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      color: isMinimumReached
                          ? AppColors.primary
                          : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),

          // SUBTOTAL
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                '₹${cartTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Delivery charges will be calculated at checkout.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),

          const SizedBox(height: 20),

          // CHECKOUT BUTTON
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: !_isLoadingMinimum && _minimumError == null
                  ? () => _handleCheckout(cartTotal)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.grey.shade300,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Proceed to Checkout',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // QUANTITY BUTTON
  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.lightGreen,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 18),
      ),
    );
  }

  // PRODUCT IMAGE
  Widget _buildProductImage(String? imageUrl) {
    final resolvedUrl = _getImageUrl(imageUrl);

    if (resolvedUrl == null) {
      return const Icon(
        Icons.shopping_basket,
        color: AppColors.primary,
        size: 40,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        resolvedUrl,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.shopping_basket,
            color: AppColors.primary,
            size: 40,
          );
        },
      ),
    );
  }

  // IMAGE URL
  String? _getImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return null;
    }

    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }

    final baseUrl = DioClient.instance.options.baseUrl;

    return Uri.parse(baseUrl).resolve(imageUrl).toString();
  }
}
