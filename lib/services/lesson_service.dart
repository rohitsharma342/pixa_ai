import 'package:get/get.dart';
import '../models/lesson.dart';
import '../utils/constants.dart';

class LessonService extends GetxController {
  static LessonService get instance => Get.find();
  
  final RxList<Lesson> _lessons = <Lesson>[].obs;
  final RxList<Lesson> _filteredLessons = <Lesson>[].obs;
  final RxString _selectedCategory = 'All'.obs;
  final RxString _searchQuery = ''.obs;
  
  List<Lesson> get lessons => _lessons;
  List<Lesson> get filteredLessons => _filteredLessons;
  String get selectedCategory => _selectedCategory.value;
  String get searchQuery => _searchQuery.value;

  @override
  void onInit() {
    super.onInit();
    _loadLessons();
  }

  void _loadLessons() {
    final lessonList = AppConstants.sampleLessons.map((lessonData) {
      return Lesson(
        id: lessonData['id'],
        title: lessonData['title'],
        description: lessonData['description'],
        category: lessonData['category'],
        difficulty: lessonData['difficulty'],
        duration: lessonData['duration'],
        image: lessonData['image'],
        content: _generateLessonContent(lessonData['title']),
        keyPhrases: _generateKeyPhrases(lessonData['title']),
        isCompleted: lessonData['isCompleted'],
        progress: lessonData['progress'],
      );
    }).toList();
    
    _lessons.value = lessonList;
    _applyFilters();
  }

  String _generateLessonContent(String title) {
    switch (title) {
      case 'Basic Greetings':
        return 'Welcome to the Basic Greetings lesson! In this lesson, you will learn how to greet people in English. Practice saying "Hello", "Good morning", "Good afternoon", and "Good evening". Remember to speak clearly and with confidence!';
      case 'Numbers 1-20':
        return 'Let\'s learn numbers from 1 to 20! Practice counting: One, Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten, Eleven, Twelve, Thirteen, Fourteen, Fifteen, Sixteen, Seventeen, Eighteen, Nineteen, Twenty.';
      case 'Present Tense':
        return 'The present tense is used to describe actions happening now. Examples: I eat, You walk, He runs, She reads, We play, They study. Practice using these verbs in sentences.';
      case 'Ordering Food':
        return 'Learn how to order food at a restaurant. Practice phrases like "I would like...", "Can I have...", "What do you recommend?", "The bill, please", and "Thank you".';
      default:
        return 'This is a comprehensive English lesson designed to improve your speaking skills.';
    }
  }

  List<String> _generateKeyPhrases(String title) {
    switch (title) {
      case 'Basic Greetings':
        return ['Hello', 'Good morning', 'Good afternoon', 'Good evening', 'Nice to meet you'];
      case 'Numbers 1-20':
        return ['One', 'Five', 'Ten', 'Fifteen', 'Twenty'];
      case 'Present Tense':
        return ['I eat', 'You walk', 'He runs', 'She reads', 'We play'];
      case 'Ordering Food':
        return ['I would like', 'Can I have', 'What do you recommend', 'The bill please'];
      default:
        return ['Practice', 'Learn', 'Speak', 'English'];
    }
  }

  void setCategory(String category) {
    _selectedCategory.value = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery.value = query;
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = _lessons.where((lesson) {
      final matchesCategory = _selectedCategory.value == 'All' || 
                             lesson.category == _selectedCategory.value;
      final matchesSearch = _searchQuery.value.isEmpty ||
                           lesson.title.toLowerCase().contains(_searchQuery.value.toLowerCase()) ||
                           lesson.description.toLowerCase().contains(_searchQuery.value.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
    
    _filteredLessons.value = filtered;
  }

  Lesson? getLessonById(String id) {
    try {
      return _lessons.firstWhere((lesson) => lesson.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Lesson> getRecommendedLessons() {
    return _lessons.where((lesson) => !lesson.isCompleted).take(3).toList();
  }

  List<Lesson> getRecentLessons() {
    return _lessons.where((lesson) => lesson.progress > 0).take(3).toList();
  }
}