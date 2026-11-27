import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegimitra_app/core/network/dio_client.dart';
import 'package:vegimitra_app/core/theme/app_colors.dart';
import 'package:vegimitra_app/features/products/presentation/providers/product_provider.dart';
import 'package:vegimitra_app/features/cart/presentation/providers/cart_provider.dart';

class ProductSection extends ConsumerWidget {
  final int userTypeId;
  final int? categoryId;

  const ProductSection({super.key, required this.userTypeId, this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = categoryId == null
        ? ref.watch(productsProvider(userTypeId))
        : ref.watch(
            productsByCategoryProvider((
              categoryId: categoryId!,
              userTypeId: userTypeId,
            )),
          );

    return _buildProductSection(context, ref, productsAsync);
  }

  Widget _buildProductSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue productsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.shopping_basket_outlined,
                    color: AppColors.secondary,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Fresh Products',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        productsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          ),

          error: (error, stackTrace) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 30),
                const SizedBox(height: 8),
                const Text('Unable to load products'),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    if (categoryId == null) {
                      ref.invalidate(productsProvider(userTypeId));
                    } else {
                      ref.invalidate(
                        productsByCategoryProvider((
                          categoryId: categoryId!,
                          userTypeId: userTypeId,
                        )),
                      );
                    }
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),

          data: (products) {
            if (products.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No products available')),
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final product = products[index];

                  return _buildProductCard(context, ref, product);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    WidgetRef ref,
    dynamic product,
  ) {
    final imageUrl = _getImageUrl(product.imageUrl);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: imageUrl == null
                  ? const Icon(
                      Icons.shopping_basket,
                      size: 50,
                      color: AppColors.primary,
                    )
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.shopping_basket,
                          size: 50,
                          color: AppColors.primary,
                        );
                      },
                    ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 3),

          Text(
            '1 ${product.unitName}',
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),

          const SizedBox(height: 4),

          Row(
            children: [
              Text(
                '₹${product.sellingPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '/ ${product.unitName}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              onPressed: () {
                final unit = product.unitName.toLowerCase().trim();

                final double initialQuantity = 1.0;

                ref
                    .read(cartProvider.notifier)
                    .addToCart(
                      productId: product.id,
                      name: product.name,
                      imageUrl: imageUrl,
                      unitName: product.unitName,
                      sellingPrice: product.sellingPrice,
                      quantity: initialQuantity,
                    );

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Icon(Icons.add, size: 20),
            ),
          ),
        ],
      ),
    );
  }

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
