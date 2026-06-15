import 'package:flutter/material.dart';

class OrderProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _orders = [];

  List<Map<String, dynamic>> get orders => List.unmodifiable(_orders);

  List<Map<String, dynamic>> ordersForUser(String userId) {
    return _orders
        .where((order) => (order['user_id'] ?? '').toString() == userId)
        .toList()
        .reversed
        .toList();
  }

  void addLocalOrder({
    required String orderId,
    required String userId,
    required num totalPrice,
    required String paymentStatus,
  }) {
    _orders.add({
      'order_id': orderId,
      'user_id': userId,
      'payment_status': paymentStatus,
      'created_at': DateTime.now().toIso8601String(),
      'total_price': totalPrice,
    });
    notifyListeners();
  }

  void clearAll() {
    _orders.clear();
    notifyListeners();
  }
}
