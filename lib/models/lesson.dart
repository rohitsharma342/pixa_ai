class Lesson {
  final String id;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final String duration;
  final String image;
  final String content;
  final String? audioUrl;
  final List<String> keyPhrases;
  final bool isCompleted;
  final double progress;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.duration,
    required this.image,
    required this.content,
    this.audioUrl,
    this.keyPhrases = const [],
    this.isCompleted = false,
    this.progress = 0.0,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      difficulty: json['difficulty'],
      duration: json['duration'],
      image: json['image'],
      content: json['content'] ?? '',
      audioUrl: json['audioUrl'],
      keyPhrases: List<String>.from(json['keyPhrases'] ?? []),
      isCompleted: json['isCompleted'] ?? false,
      progress: (json['progress'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'duration': duration,
      'image': image,
      'content': content,
      'audioUrl': audioUrl,
      'keyPhrases': keyPhrases,
      'isCompleted': isCompleted,
      'progress': progress,
    };
  }
}