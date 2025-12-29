import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService extends GetxController {
  static AuthService get instance => Get.find();
  
  final Rx<User?> _currentUser = Rx<User?>(null);
  User? get currentUser => _currentUser.value;
  bool get isLoggedIn => _currentUser.value != null;

  @override
  void onInit() {
    super.onInit();
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userEmail = prefs.getString('user_email');
      final userName = prefs.getString('user_name');
      
      if (userEmail != null && userName != null) {
        _currentUser.value = User(
          id: '1',
          name: userName,
          email: userEmail,
          createdAt: DateTime.now(),
          totalLessonsCompleted: 5,
          overallProgress: 0.35,
        );
      }
    } catch (e) {
      print('Error loading user from storage: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      // Simple validation for demo
      if (email.isNotEmpty && password.length >= 6) {
        final user = User(
          id: '1',
          name: 'John Doe',
          email: email,
          createdAt: DateTime.now(),
          totalLessonsCompleted: 5,
          overallProgress: 0.35,
        );
        
        _currentUser.value = user;
        await _saveUserToStorage(user);
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );
      
      _currentUser.value = user;
      await _saveUserToStorage(user);
      return true;
    } catch (e) {
      print('Registration error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _currentUser.value = null;
    } catch (e) {
      print('Logout error: $e');
    }
  }

  Future<void> _saveUserToStorage(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', user.email);
      await prefs.setString('user_name', user.name);
    } catch (e) {
      print('Error saving user to storage: $e');
    }
  }
}