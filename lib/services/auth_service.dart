import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String _userKey = 'current_user';
  
  // Static data for demo purposes
  final List<Map<String, dynamic>> _demoUsers = [
    {
      'id': '1',
      'name': 'Demo User',
      'email': 'demo@pixaai.com',
      'password': 'password123',
      'profileImage': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
      'createdAt': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
      'totalLessonsCompleted': 15,
      'overallProgress': 68.5,
    },
  ];
  
  Future<User?> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    final userData = _demoUsers.firstWhere(
      (user) => user['email'] == email && user['password'] == password,
      orElse: () => {},
    );
    
    if (userData.isNotEmpty) {
      final user = User.fromJson(userData);
      await _saveUser(user);
      return user;
    }
    
    return null;
  }
  
  Future<User?> register(String name, String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Check if email already exists
    final existingUser = _demoUsers.any((user) => user['email'] == email);
    if (existingUser) {
      return null;
    }
    
    // Create new user
    final newUserData = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name,
      'email': email,
      'password': password,
      'profileImage': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
      'createdAt': DateTime.now().toIso8601String(),
      'totalLessonsCompleted': 0,
      'overallProgress': 0.0,
    };
    
    _demoUsers.add(newUserData);
    final user = User.fromJson(newUserData);
    await _saveUser(user);
    return user;
  }
  
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
  
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    
    if (userJson != null) {
      final userData = jsonDecode(userJson);
      return User.fromJson(userData);
    }
    
    return null;
  }
  
  Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }
}