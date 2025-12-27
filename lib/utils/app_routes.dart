import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/registration_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/lesson_detail_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/settings_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String lessonDetail = '/lesson-detail';
  static const String progress = '/progress';
  static const String settings = '/settings';
  
  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegistrationScreen(),
    dashboard: (context) => const DashboardScreen(),
    lessonDetail: (context) => const LessonDetailScreen(),
    progress: (context) => const ProgressScreen(),
    settings: (context) => const SettingsScreen(),
  };
}