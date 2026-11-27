import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/product_model.dart';

class ProductRepository {
  final Dio dio;

  ProductRepository({Dio? dio}) : dio = dio ?? DioClient.instance;
  final Map<(int, int), List<ProductModel>> _categoryCache = {};
  final Map<int, List<ProductModel>> _cache = {};

  Future<List<ProductModel>> getProducts({
    required int userTypeId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache.containsKey(userTypeId)) {
      return _cache[userTypeId]!;
    }

    final response = await dio.get(
      ApiEndpoints.products,
      queryParameters: {'userTypeId': userTypeId},
    );

    final responseData = response.data;

    final List<dynamic> items = responseData is List
        ? responseData
        : responseData['data'];

    final products = items
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    return products;
  }

  Future<List<ProductModel>> getProductsByCategory({
    required int categoryId,
    required int userTypeId,
    bool forceRefresh = false,
  }) async {
    final cacheKey = (categoryId, userTypeId);

    if (!forceRefresh && _categoryCache.containsKey(cacheKey)) {
      return _categoryCache[cacheKey]!;
    }

    final response = await dio.get(
      '${ApiEndpoints.products}/category/$categoryId',
      queryParameters: {'userTypeId': userTypeId},
    );

    final responseData = response.data;

    final List<dynamic> items = responseData is List
        ? responseData
        : responseData['data'];

    final products = items
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    _categoryCache[cacheKey] = products;

    return products;
  }
}
