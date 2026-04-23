import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class StorageService {
  static const String _cartKey = 'cart';
  static const String _lastCheckoutKey = 'last_checkout';

  Future<void> saveCart(List<Product> cart) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> cartJson = cart
          .map((product) => jsonEncode(product.toJson()))
          .toList();
      await prefs.setStringList(_cartKey, cartJson);
      print("Cart saved successfully: ${cart.length} items");
    } catch (e) {
      print("Error saving cart: $e");
      rethrow;
    }
  }

  Future<List<Product>> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? cartJson = prefs.getStringList(_cartKey);

      if (cartJson == null || cartJson.isEmpty) {
        return [];
      }

      return cartJson
          .map((jsonString) => Product.fromJson(jsonDecode(jsonString)))
          .toList();
    } catch (e) {
      print("Error loading cart: $e");
      return [];
    }
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  Future<void> saveLastCheckoutTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCheckoutKey, DateTime.now().toIso8601String());
  }

  Future<DateTime?> getLastCheckoutTime() async {
    final prefs = await SharedPreferences.getInstance();
    final String? timeString = prefs.getString(_lastCheckoutKey);
    if (timeString != null) {
      return DateTime.parse(timeString);
    }
    return null;
  }
}
