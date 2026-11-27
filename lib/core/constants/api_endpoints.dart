class ApiEndpoints {
  ApiEndpoints._();

  // Android emulator connects to Windows localhost through 10.0.2.2.
  static const String baseUrl = 'https://localhost:7032';

  static const String userTypes = '/api/master/user-types';
  static const String categories = '/api/master/categories';
  static const String products = '/api/products';
}
