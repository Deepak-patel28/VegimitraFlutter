import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user_type_model.dart';
import '../../data/repositories/user_type_repository.dart';

final userTypeRepositoryProvider = Provider<UserTypeRepository>((ref) {
  return UserTypeRepository();
});

final userTypesProvider = FutureProvider<List<UserTypeModel>>((ref) async {
  ref.keepAlive();

  final repository = ref.watch(userTypeRepositoryProvider);
  return repository.getUserTypes();
});
