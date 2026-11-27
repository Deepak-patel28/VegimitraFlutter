import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../../../services/account_context_service.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final userTypeId = await AccountContextService.getUserTypeId();

  if (userTypeId == null) {
    throw Exception('Account type not selected.');
  }

  final repository = ref.watch(categoryRepositoryProvider);

  return repository.getCategories(userTypeId: userTypeId);
});
