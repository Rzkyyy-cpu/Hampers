import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hamper.dart';

class WishlistProvider with ChangeNotifier {
  List<Hamper> _wishlist = [];
  final String _prefKey = 'user_wishlist';

  List<Hamper> get wishlist => _wishlist;

  WishlistProvider() {
    _loadFromPrefs();
  }

  bool isFavorite(int id) {
    return _wishlist.any((h) => h.id == id);
  }

  void toggleFavorite(Hamper hamper) {
    final index = _wishlist.indexWhere((h) => h.id == hamper.id);
    if (index >= 0) {
      _wishlist.removeAt(index);
    } else {
      _wishlist.add(hamper);
    }
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_prefKey);
    if (data != null) {
      final List decoded = jsonDecode(data);
      _wishlist = decoded.map((h) => Hamper.fromJson(h)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_wishlist.map((h) => h.toJson()).toList());
    await prefs.setString(_prefKey, data);
  }
}
