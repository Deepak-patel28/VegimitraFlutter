import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Dio dio;

  CategoryRepository({Dio? dio}) : dio = dio ?? DioClient.instance;

  final Map<int, List<CategoryModel>> _cache = {};

  Future<List<CategoryModel>> getCategories({
    required int userTypeId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache.containsKey(userTypeId)) {
      return _cache[userTypeId]!;
    }

    final response = await dio.get(
      ApiEndpoints.categories,
      queryParameters: {'userTypeId': userTypeId},
    );

    final responseData = response.data;

    final List<dynamic> items = responseData is List
        ? responseData
        : responseData['data'];

    final categories = items
        .map((item) => CategoryModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    return categories;
  }
}
