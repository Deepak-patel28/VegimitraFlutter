import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AccountContextService {
  static const String _userTypeIdKey = 'userTypeId';
  static const String _userTypeNameKey = 'userTypeName';
  static const String _userTypeCodeKey = 'userTypeCode';
  static const String _minOrderPriceKey = 'minOrderPrice';

  // Save selected account type
  static Future<void> saveAccountType({
    required int userTypeId,
    required String userTypeName,
    required String userTypeCode,
    required double minOrderPrice,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    debugPrint('--- Saving Account Context ---');
    debugPrint('User Type ID: $userTypeId');
    debugPrint('User Type Name: $userTypeName');
    debugPrint('User Type Code: $userTypeCode');
    debugPrint('Min Order Price: $minOrderPrice');

    await prefs.setInt(_userTypeIdKey, userTypeId);
    await prefs.setString(_userTypeNameKey, userTypeName);
    await prefs.setString(_userTypeCodeKey, userTypeCode);
    await prefs.setDouble(_minOrderPriceKey, minOrderPrice);

    debugPrint('Account Context Saved Successfully');
  }

  // Get minimum order price
  static Future<double> getMinOrderPrice() async {
    final prefs = await SharedPreferences.getInstance();

    final price = prefs.getDouble(_minOrderPriceKey) ?? 0.0;

    debugPrint('--- Reading Minimum Order Price ---');
    debugPrint('Min Order Price Retrieved: $price');

    return price;
  }

  // Get selected account type ID
  static Future<int?> getUserTypeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userTypeIdKey);
  }

  // Get selected account type name
  static Future<String?> getUserTypeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userTypeNameKey);
  }

  // Get selected account type code
  static Future<String?> getUserTypeCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userTypeCodeKey);
  }

  // Clear selected account type
  static Future<void> clearAccountType() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_userTypeIdKey);
    await prefs.remove(_userTypeNameKey);
    await prefs.remove(_userTypeCodeKey);
    await prefs.remove(_minOrderPriceKey);
  }
}
