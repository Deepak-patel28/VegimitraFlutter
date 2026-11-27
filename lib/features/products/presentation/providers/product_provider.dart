import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

final productsProvider = FutureProvider.family<List<ProductModel>, int>((
  ref,
  userTypeId,
) async {
  final repository = ref.watch(productRepositoryProvider);

  return repository.getProducts(userTypeId: userTypeId);
});

final productsByCategoryProvider =
    FutureProvider.family<
      List<ProductModel>,
      ({int categoryId, int userTypeId})
    >((ref, params) async {
      final repository = ref.watch(productRepositoryProvider);

      return repository.getProductsByCategory(
        categoryId: params.categoryId,
        userTypeId: params.userTypeId,
      );
    });
