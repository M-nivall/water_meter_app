import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _userName;
  int? _userId;
  String? _sessionId;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get userName => _userName;
  int? get userId => _userId;

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.login(
        username: username,
        password: password,
      );

      if (response['success'] == true) {
        _isAuthenticated = true;
        _userName = response['user_name'];
        _userId = response['user_id'];
        _sessionId = response['session_id'];
      }

      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> logout() async {
    _isLoading = true;
    notifyListeners();
    try {

      final response = await _apiService.logout();

      if (response['success'] == true) {
        _isAuthenticated = false;
        _userName = null;
        _userId = null;
        _sessionId = null;
      }

      return response;
      
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<dynamic>> getCustomers() async {
    if (!_isAuthenticated) {
      throw Exception('User not authenticated');
    }
    _isLoading = true;
    notifyListeners();
    try {
      return await _apiService.getCustomers();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
