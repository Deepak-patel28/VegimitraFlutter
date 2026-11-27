import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_type_model.dart';

class UserTypeRepository {
  final Dio dio;
  Future<List<UserTypeModel>>? _inFlightRequest;
  List<UserTypeModel>? _cachedUserTypes;
  int _requestGeneration = 0;

  UserTypeRepository({Dio? dio}) : dio = dio ?? DioClient.instance;

  Future<List<UserTypeModel>> getUserTypes({bool forceRefresh = false}) {
    if (forceRefresh) {
      clearCache();
    }

    if (!forceRefresh && _cachedUserTypes != null) {
      return Future.value(_cachedUserTypes);
    }

    if (!forceRefresh && _inFlightRequest != null) {
      return _inFlightRequest!;
    }

    final generation = _requestGeneration;
    final request = _fetchUserTypes(generation);
    _inFlightRequest = request;

    return request.whenComplete(() {
      if (identical(_inFlightRequest, request)) {
        _inFlightRequest = null;
      }
    });
  }

  Future<List<UserTypeModel>> _fetchUserTypes(int generation) async {
    final response = await dio.get(ApiEndpoints.userTypes);
    final responseData = response.data;

    final List<dynamic> items;

    if (responseData is List) {
      items = responseData;
    } else if (responseData is Map && responseData['data'] is List) {
      items = responseData['data'] as List<dynamic>;
    } else {
      throw const FormatException(
        'Unexpected response format from GetUserTypes',
      );
    }

    final userTypes = items
        .map((item) => UserTypeModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    if (generation == _requestGeneration) {
      _cachedUserTypes = userTypes;
    }
    return userTypes;
  }

  void clearCache() {
    _requestGeneration++;
    _cachedUserTypes = null;
    _inFlightRequest = null;
  }
}
