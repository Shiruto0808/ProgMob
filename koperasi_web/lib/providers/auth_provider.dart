import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  final ApiService _apiService = ApiService();

  User? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    if (_token != null) {
      try {
        await fetchUser();
      } catch (e) {
        await logout();
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.post('/login', {
        'email': email,
        'password': password,
      });
      
      print('Login Response: $response'); // Debugging
      
      if (response != null) {
        if (response['data'] != null && response['data']['token'] != null) {
          _token = response['data']['token'];
        } else if (response['token'] != null) {
          _token = response['token'];
        } else if (response['access_token'] != null) {
          _token = response['access_token'];
        }
      }

      if (_token == null) {
         throw Exception("Token not found in response.");
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await fetchUser();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('Login Error: $e'); // Debugging
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String passwordConfirmation) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.post('/register', {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchUser() async {
    final response = await _apiService.get('/user');
    _user = User.fromJson(response);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _apiService.get('/logout');
    } catch (e) {
      // Ignore if fail
    }
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}
