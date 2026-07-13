import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;

  bool _isAdmin = false;
  bool _isLoading = false;

  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;

  AuthProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString('admin_key');
    if (key != null) {
      _isAdmin = await _apiService.checkIfAdmin(key);
    } else {
      _isAdmin = false;
    }
    notifyListeners();
  }

  Future<String?> signIn(String adminKey) async {
    _isLoading = true;
    notifyListeners();

    try {
      final isValid = await _apiService.checkIfAdmin(adminKey);
      if (isValid) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_key', adminKey);
        _isAdmin = true;
        _isLoading = false;
        notifyListeners();
        return null;
      } else {
        _isAdmin = false;
        _isLoading = false;
        notifyListeners();
        return "Access Denied: Invalid Admin Key.";
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_key');
    
    _isAdmin = false;
    _isLoading = false;
    notifyListeners();
  }
}
