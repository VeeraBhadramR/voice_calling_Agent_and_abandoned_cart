import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/product.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';

class CartController extends ChangeNotifier {
  Timer? _abandonedCartTimer;
  bool _reminderSent = false;
  int _reminderCount = 0;
  List<Map<String, dynamic>> _abandonedCartLogs = [];

  List<Map<String, dynamic>> get abandonedCartLogs => _abandonedCartLogs;
  int get reminderCount => _reminderCount;

  void _checkForCartReminder() {
    _cancelAbandonedCartTimer();

    if (_cart.isNotEmpty && !_reminderSent) {
      _startAbandonedCartTimer();
    }
  }

  void _startAbandonedCartTimer() {
    _abandonedCartTimer = Timer(Duration(seconds: 30), () {
      if (_cart.isNotEmpty && !_reminderSent) {
        _sendAbandonedCartReminder();
      }
    });
  }

  Future<void> _sendAbandonedCartReminder() async {
    _reminderSent = true;
    _reminderCount++;

    String urgencyLevel = _reminderCount == 1
        ? "first"
        : _reminderCount == 2
        ? "second"
        : "final";

    await _logAbandonedCart(urgencyLevel);

    if (_reminderCount == 1) {
      await _voiceService.speakFirstReminder(
        _cart.length,
        totalPrice,
        _cart.map((p) => p.name).toList(),
      );
    } else if (_reminderCount == 2) {
      await _voiceService.speakSecondReminder(
        _cart.length,
        totalPrice,
        _cart.map((p) => p.name).toList(),
      );
    } else {
      await _voiceService.speakFinalReminder(
        _cart.length,
        totalPrice,
        _cart.map((p) => p.name).toList(),
      );
    }

    notifyListeners();
  }

  Future<void> _logAbandonedCart(String urgencyLevel) async {
    final abandonedCartData = {
      'timestamp': DateTime.now().toIso8601String(),
      'itemCount': _cart.length,
      'totalPrice': totalPrice,
      'items': _cart.map((p) => p.toJson()).toList(),
      'reminderCount': _reminderCount,
      'urgencyLevel': urgencyLevel,
    };

    _abandonedCartLogs.add(abandonedCartData);

    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> savedLogs = prefs.getStringList('abandoned_carts') ?? [];
      savedLogs.add(jsonEncode(abandonedCartData));
      await prefs.setStringList('abandoned_carts', savedLogs);
    } catch (e) {
      debugPrint("Error logging abandoned cart: $e");
    }
  }

  void _cancelAbandonedCartTimer() {
    _abandonedCartTimer?.cancel();
    _abandonedCartTimer = null;
  }

  void _resetReminder() {
    _reminderSent = false;
    _lastReminderTime = null;
    _cancelAbandonedCartTimer();
    if (_cart.isNotEmpty) {
      _startAbandonedCartTimer();
    }
  }

  void remove(int index) {
    if (index < _cart.length) {
      _cart.removeAt(index);
      _saveCartToStorage();
      _resetReminder();
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    _saveCartToStorage();
    _cancelAbandonedCartTimer();
    _reminderSent = false;
    _reminderCount = 0;
    notifyListeners();
  }

  void checkout() async {
    await _voiceService.speakOrderConfirmation();
    _cart.clear();
    _saveCartToStorage();
    _cancelAbandonedCartTimer();
    _reminderSent = false;
    _reminderCount = 0;
    notifyListeners();
  }

  // Add method to get abandoned cart statistics
  Map<String, dynamic> getAbandonedCartStats() {
    if (_abandonedCartLogs.isEmpty) {
      return {'totalAbandoned': 0, 'totalValue': 0, 'averageItems': 0};
    }

    int totalAbandoned = _abandonedCartLogs.length;
    int totalValue = _abandonedCartLogs.fold(
      0,
      (sum, log) => sum + (log['totalPrice'] as int),
    );
    double averageItems =
        _abandonedCartLogs.fold(
          0,
          (sum, log) => sum + (log['itemCount'] as int),
        ) /
        totalAbandoned;

    return {
      'totalAbandoned': totalAbandoned,
      'totalValue': totalValue,
      'averageItems': averageItems,
    };
  }

  List<Product> _cart = [];
  bool _isLoading = false;
  final StorageService _storageService = StorageService();
  final VoiceService _voiceService = VoiceService();

  bool _hasReminded = false;
  DateTime? _lastReminderTime;

  List<Product> get cart => _cart;
  bool get isLoading => _isLoading;

  int get totalPrice => _cart.fold(0, (sum, item) => sum + item.price);

  int get itemCount => _cart.length;

  int getItemQuantity(Product product) {
    return _cart.where((item) => item.id == product.id).length;
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      _cart = await _storageService.loadCart();
      _checkForCartReminder();
    } catch (e) {
      debugPrint("Error loading cart: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void add(Product product) {
    _cart.add(product);
    _saveCartToStorage();
    _checkForCartReminder();
    notifyListeners();
  }

  void removeProduct(Product product) {
    _cart.removeWhere((item) => item.id == product.id);
    _saveCartToStorage();
    _resetReminder();
    notifyListeners();
  }

  Future<void> _saveCartToStorage() async {
    try {
      await _storageService.saveCart(_cart);
    } catch (e) {
      debugPrint("Error saving cart: $e");
    }
  }

  Future<void> _triggerReminder() async {
    _hasReminded = true;
    _lastReminderTime = DateTime.now();
    await _voiceService.speakReminder(_cart.length, totalPrice);
    notifyListeners();
  }

  void manualReminder() {
    if (_cart.isNotEmpty) {
      _triggerReminder();
    }
  }
}
