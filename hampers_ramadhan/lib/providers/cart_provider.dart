import 'package:flutter/material.dart';
import '../models/hamper.dart';

class CartItem {
  final Hamper hamper;
  int quantity;
  String? greetingMessage;

  CartItem({required this.hamper, this.quantity = 1, this.greetingMessage});
}

class CartProvider with ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.hamper.price * cartItem.quantity;
    });
    return total;
  }

  void addItem(Hamper hamper, {String? greeting}) {
    if (_items.containsKey(hamper.id)) {
      _items.update(
        hamper.id!,
        (existing) => CartItem(
          hamper: existing.hamper,
          quantity: existing.quantity + 1,
          greetingMessage: greeting ?? existing.greetingMessage,
        ),
      );
    } else {
      _items.putIfAbsent(
        hamper.id!,
        () => CartItem(hamper: hamper, greetingMessage: greeting),
      );
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
