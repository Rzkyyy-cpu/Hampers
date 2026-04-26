import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/hamper.dart';
import '../services/database_helper.dart';
import '../services/api_config.dart';

class HamperProvider with ChangeNotifier {
  final String _baseUrl = ApiConfig.baseUrl;
  
  List<Hamper> _hampers = [];
  List<String> _categories = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _currentCategory = '';
  String _searchQuery = '';

  List<Hamper> get hampers => _hampers;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    try {
      _errorMessage = '';
      final response = await http.get(Uri.parse('$_baseUrl/categories'));
      final data = jsonDecode(response.body);
      if (data['success']) {
        _categories = List<String>.from(data['data']);
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching categories: $e');
    }
  }

  Future<void> fetchHampers({String? category, String? search}) async {
    _isLoading = true;
    _errorMessage = '';
    _currentCategory = category ?? _currentCategory;
    _searchQuery = search ?? _searchQuery;
    notifyListeners();

    try {
      final queryParams = <String, String>{'limit': '100'};
      if (_currentCategory.isNotEmpty) queryParams['category'] = _currentCategory;
      if (_searchQuery.isNotEmpty) queryParams['search'] = _searchQuery;

      final uri = Uri.parse('$_baseUrl/hampers').replace(queryParameters: queryParams);
      final response = await http.get(uri).timeout(const Duration(seconds: 5));
      final data = jsonDecode(response.body);

      if (data['success']) {
        _hampers = (data['data'] as List).map((h) => Hamper.fromJson(h)).toList();
        await DatabaseHelper.instance.cacheHampers(_hampers);
      } else {
        _errorMessage = data['message'] ?? 'Gagal mengambil data';
      }
    } catch (e) {
      _hampers = await DatabaseHelper.instance.getCachedHampers();
      if (_hampers.isEmpty) {
        _errorMessage = 'Koneksi gagal dan tidak ada data cache.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> addHamper(Hamper hamper, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/hampers'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(hamper.toJson()),
      );
      final data = jsonDecode(response.body);
      if (data['success']) fetchHampers();
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Gagal menambah data'};
    }
  }

  Future<Map<String, dynamic>> updateHamper(int id, Hamper hamper, String token) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/hampers/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(hamper.toJson()),
      );
      final data = jsonDecode(response.body);
      if (data['success']) fetchHampers();
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Gagal memperbarui data'};
    }
  }

  Future<Map<String, dynamic>> deleteHamper(int id, String token) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/hampers/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      final data = jsonDecode(response.body);
      if (data['success']) fetchHampers();
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Gagal menghapus data'};
    }
  }
}
