import '../models/lesson.dart';
import '../models/progress.dart';

class LessonService {
  // Static demo data
  final List<Lesson> _demoLessons = [
    Lesson(
      id: '1',
      title: 'Basic Greetings',
      description: 'Learn how to say hello and introduce yourself',
      category: 'Vocabulary',
      content: 'Hello, my name is... Nice to meet you. How are you today?',
      imageUrl: 'https://images.unsplash.com/photo-1573164713714-d95e436ab8d6?w=300&h=200&fit=crop',
      duration: 10,
      difficulty: 'Beginner',
      keywords: ['hello', 'greetings', 'introduction'],
    ),
    Lesson(
      id: '2',
      title: 'Colors and Shapes',
      description: 'Identify and pronounce different colors and shapes',
      category: 'Vocabulary',
      content: 'Red, blue, green, yellow. Circle, square, triangle, rectangle.',
      imageUrl: 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=300&h=200&fit=crop',
      duration: 15,
      difficulty: 'Beginner',
      keywords: ['colors', 'shapes', 'basic'],
    ),
    Lesson(
      id: '3',
      title: 'Pronunciation Practice',
      description: 'Practice difficult English sounds',
      category: 'Pronunciation',
      content: 'Th sounds: think, three, that, this. R sounds: red, run, car, door.',
      imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=300&h=200&fit=crop',
      duration: 20,
      difficulty: 'Intermediate',
      keywords: ['pronunciation', 'sounds', 'practice'],
    ),
    Lesson(
      id: '4',
      title: 'Present Tense',
      description: 'Learn how to use present tense verbs correctly',
      category: 'Grammar',
      content: 'I am, you are, he/she is. I play, you play, he/she plays.',
      imageUrl: 'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=300&h=200&fit=crop',
      duration: 25,
      difficulty: 'Intermediate',
      keywords: ['grammar', 'verbs', 'present tense'],
    ),
    Lesson(
      id: '5',
      title: 'Daily Conversation',
      description: 'Practice everyday conversations',
      category: 'Conversation',
      content: 'What did you do today? I went to school. Did you have lunch?',
      imageUrl: 'https://images.unsplash.com/photo-1521790361543-f645cf042ec4?w=300&h=200&fit=crop',
      duration: 30,
      difficulty: 'Advanced',
      keywords: ['conversation', 'daily', 'practice'],
    ),
  ];
  
  final List<Progress> _demoProgress = [
    Progress(
      userId: '1',
      lessonId: '1',
      completionPercentage: 100.0,
      pronunciationScore: 85.0,
      lastAccessed: DateTime.now().subtract(const Duration(days: 2)),
      timeSpent: 12,
      feedback: {'accuracy': 'Good', 'improvement': 'Try to speak more clearly'},
    ),
    Progress(
      userId: '1',
      lessonId: '2',
      completionPercentage: 75.0,
      pronunciationScore: 78.0,
      lastAccessed: DateTime.now().subtract(const Duration(days: 1)),
      timeSpent: 18,
      feedback: {'accuracy': 'Fair', 'improvement': 'Focus on vowel sounds'},
    ),
  ];
  
  final List<WeeklyProgress> _demoWeeklyProgress = [
    WeeklyProgress(
      weekStartDate: '2024-01-01',
      lessonsCompleted: 3,
      averageScore: 82.5,
      totalTimeSpent: 45,
    ),
    WeeklyProgress(
      weekStartDate: '2024-01-08',
      lessonsCompleted: 5,
      averageScore: 88.2,
      totalTimeSpent: 67,
    ),
    WeeklyProgress(
      weekStartDate: '2024-01-15',
      lessonsCompleted: 4,
      averageScore: 85.7,
      totalTimeSpent: 52,
    ),
    WeeklyProgress(
      weekStartDate: '2024-01-22',
      lessonsCompleted: 6,
      averageScore: 91.3,
      totalTimeSpent: 78,
    ),
  ];
  
  Future<List<Lesson>> getAllLessons() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    return _demoLessons;
  }
  
  Future<Lesson?> getLessonById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _demoLessons.firstWhere((lesson) => lesson.id == id);
    } catch (e) {
      return null;
    }
  }
  
  Future<List<Progress>> getUserProgress() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _demoProgress;
  }
  
  Future<List<WeeklyProgress>> getWeeklyProgress() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _demoWeeklyProgress;
  }
  
  Future<Progress?> getLessonProgress(String lessonId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _demoProgress.firstWhere((p) => p.lessonId == lessonId);
    } catch (e) {
      return null;
    }
  }
  
  Future<bool> updateProgress(Progress progress) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In real app, this would update the backend
    final existingIndex = _demoProgress.indexWhere(
        (p) => p.lessonId == progress.lessonId);
    
    if (existingIndex != -1) {
      _demoProgress[existingIndex] = progress;
    } else {
      _demoProgress.add(progress);
    }
    
    return true;
  }
}