class AppConstants {
  static const String appName = 'Pixa AI';
  static const String tagline = 'Made With BrainBox';
  static const String splashLogo = 'https://images.unsplash.com/photo-1606092195730-5d7b9af1efc5?w=300&h=300&fit=crop&crop=center';
  
  // Animation durations
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double buttonHeight = 48.0;
  static const double cardElevation = 4.0;
  
  // Demo Credentials
  static const String demoEmail = 'demo@pixaai.com';
  static const String demoPassword = 'demo123';
  
  // Categories
  static const List<String> categories = [
    'All',
    'Vocabulary',
    'Pronunciation',
    'Grammar',
    'Conversation'
  ];
  
  // Static data
  static const List<Map<String, dynamic>> sampleLessons = [
    {
      'id': '1',
      'title': 'Basic Greetings',
      'description': 'Learn how to say hello and introduce yourself',
      'category': 'Vocabulary',
      'difficulty': 'Beginner',
      'duration': '5 min',
      'image': 'https://images.unsplash.com/photo-1577563908411-5077b6dc7624?w=400&h=250&fit=crop',
      'isCompleted': false,
      'progress': 0.0,
    },
    {
      'id': '2',
      'title': 'Numbers 1-20',
      'description': 'Practice counting and number pronunciation',
      'category': 'Pronunciation',
      'difficulty': 'Beginner',
      'duration': '8 min',
      'image': 'https://images.unsplash.com/photo-1632286354260-a3d2a8e9e9d4?w=400&h=250&fit=crop',
      'isCompleted': true,
      'progress': 1.0,
    },
    {
      'id': '3',
      'title': 'Present Tense',
      'description': 'Understanding present tense verbs',
      'category': 'Grammar',
      'difficulty': 'Intermediate',
      'duration': '12 min',
      'image': 'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=400&h=250&fit=crop',
      'isCompleted': false,
      'progress': 0.3,
    },
    {
      'id': '4',
      'title': 'Ordering Food',
      'description': 'Practice restaurant conversations',
      'category': 'Conversation',
      'difficulty': 'Intermediate',
      'duration': '10 min',
      'image': 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=400&h=250&fit=crop',
      'isCompleted': false,
      'progress': 0.0,
    },
  ];
}