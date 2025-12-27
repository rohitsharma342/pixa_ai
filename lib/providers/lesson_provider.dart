import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../services/lesson_service.dart';

class LessonProvider with ChangeNotifier {
  List<Lesson> _lessons = [];
  List<Lesson> _filteredLessons = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final LessonService _lessonService = LessonService();
  
  List<Lesson> get lessons => _filteredLessons;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  Future<void> loadLessons() async {
    _setLoading(true);
    
    try {
      _lessons = await _lessonService.getAllLessons();
      _applyFilters();
    } catch (e) {
      // Handle error
    } finally {
      _setLoading(false);
    }
  }
  
  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }
  
  void _applyFilters() {
    _filteredLessons = _lessons.where((lesson) {
      bool categoryMatch = _selectedCategory == 'All' || 
                          lesson.category == _selectedCategory;
      bool searchMatch = _searchQuery.isEmpty ||
                        lesson.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                        lesson.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return categoryMatch && searchMatch;
    }).toList();
  }
  
  Lesson? getLessonById(String id) {
    try {
      return _lessons.firstWhere((lesson) => lesson.id == id);
    } catch (e) {
      return null;
    }
  }
  
  List<Lesson> getRecommendedLessons() {
    return _lessons.where((lesson) => !lesson.isCompleted).take(5).toList();
  }
  
  List<Lesson> getRecentLessons() {
    return _lessons.where((lesson) => lesson.isCompleted).take(3).toList();
  }
}