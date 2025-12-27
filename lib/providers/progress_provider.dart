import 'package:flutter/material.dart';
import '../models/progress.dart';
import '../services/lesson_service.dart';

class ProgressProvider with ChangeNotifier {
  List<Progress> _progressList = [];
  List<WeeklyProgress> _weeklyProgress = [];
  bool _isLoading = false;
  final LessonService _lessonService = LessonService();
  
  List<Progress> get progressList => _progressList;
  List<WeeklyProgress> get weeklyProgress => _weeklyProgress;
  bool get isLoading => _isLoading;
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  Future<void> loadProgress() async {
    _setLoading(true);
    
    try {
      _progressList = await _lessonService.getUserProgress();
      _weeklyProgress = await _lessonService.getWeeklyProgress();
    } catch (e) {
      // Handle error
    } finally {
      _setLoading(false);
    }
  }
  
  double getOverallProgress() {
    if (_progressList.isEmpty) return 0.0;
    
    double totalProgress = _progressList
        .map((p) => p.completionPercentage)
        .reduce((a, b) => a + b);
    
    return totalProgress / _progressList.length;
  }
  
  double getAveragePronunciationScore() {
    if (_progressList.isEmpty) return 0.0;
    
    double totalScore = _progressList
        .map((p) => p.pronunciationScore)
        .reduce((a, b) => a + b);
    
    return totalScore / _progressList.length;
  }
  
  int getTotalLessonsCompleted() {
    return _progressList.where((p) => p.completionPercentage >= 100).length;
  }
  
  int getTotalTimeSpent() {
    return _progressList
        .map((p) => p.timeSpent)
        .fold(0, (a, b) => a + b);
  }
  
  Progress? getProgressForLesson(String lessonId) {
    try {
      return _progressList.firstWhere((p) => p.lessonId == lessonId);
    } catch (e) {
      return null;
    }
  }
  
  Future<void> updateProgress(Progress progress) async {
    final existingIndex = _progressList.indexWhere(
        (p) => p.lessonId == progress.lessonId);
    
    if (existingIndex != -1) {
      _progressList[existingIndex] = progress;
    } else {
      _progressList.add(progress);
    }
    
    notifyListeners();
  }
}