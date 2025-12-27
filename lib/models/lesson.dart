class Lesson {
  final String id;
  final String title;
  final String description;
  final String category;
  final String content;
  final String? imageUrl;
  final String? audioUrl;
  final int duration;
  final String difficulty;
  final bool isCompleted;
  final double progress;
  final List<String> keywords;
  
  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.content,
    this.imageUrl,
    this.audioUrl,
    required this.duration,
    required this.difficulty,
    this.isCompleted = false,
    this.progress = 0.0,
    this.keywords = const [],
  });
  
  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      content: json['content'],
      imageUrl: json['imageUrl'],
      audioUrl: json['audioUrl'],
      duration: json['duration'],
      difficulty: json['difficulty'],
      isCompleted: json['isCompleted'] ?? false,
      progress: json['progress']?.toDouble() ?? 0.0,
      keywords: List<String>.from(json['keywords'] ?? []),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'content': content,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'duration': duration,
      'difficulty': difficulty,
      'isCompleted': isCompleted,
      'progress': progress,
      'keywords': keywords,
    };
  }
}