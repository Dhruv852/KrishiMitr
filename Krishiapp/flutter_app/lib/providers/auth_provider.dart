import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:krishimitr/models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  Future<void> login(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      // For demo purposes, create a mock user
      _user = User(
        id: '1',
        name: 'Demo Farmer',
        phone: phone,
        district: 'Durg',
        state: 'Chhattisgarh',
      );
      
      // Save to shared preferences
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('user_id', _user!.id);
      prefs.setString('user_name', _user!.name);
      prefs.setString('user_phone', _user!.phone);
      prefs.setString('user_district', _user!.district);
      prefs.setString('user_state', _user!.state);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      
      if (userId != null) {
        _user = User(
          id: userId,
          name: prefs.getString('user_name') ?? 'User',
          phone: prefs.getString('user_phone') ?? '',
          district: prefs.getString('user_district') ?? '',
          state: prefs.getString('user_state') ?? '',
        );
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_phone');
      await prefs.remove('user_district');
      await prefs.remove('user_state');
      
      _user = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

