class Progress {
  final String userId;
  final String lessonId;
  final double completionPercentage;
  final double pronunciationScore;
  final DateTime lastAccessed;
  final int timeSpent;
  final Map<String, dynamic> feedback;
  
  Progress({
    required this.userId,
    required this.lessonId,
    required this.completionPercentage,
    required this.pronunciationScore,
    required this.lastAccessed,
    required this.timeSpent,
    this.feedback = const {},
  });
  
  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      userId: json['userId'],
      lessonId: json['lessonId'],
      completionPercentage: json['completionPercentage']?.toDouble() ?? 0.0,
      pronunciationScore: json['pronunciationScore']?.toDouble() ?? 0.0,
      lastAccessed: DateTime.parse(json['lastAccessed']),
      timeSpent: json['timeSpent'] ?? 0,
      feedback: json['feedback'] ?? {},
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'lessonId': lessonId,
      'completionPercentage': completionPercentage,
      'pronunciationScore': pronunciationScore,
      'lastAccessed': lastAccessed.toIso8601String(),
      'timeSpent': timeSpent,
      'feedback': feedback,
    };
  }
}

class WeeklyProgress {
  final String weekStartDate;
  final int lessonsCompleted;
  final double averageScore;
  final int totalTimeSpent;
  
  WeeklyProgress({
    required this.weekStartDate,
    required this.lessonsCompleted,
    required this.averageScore,
    required this.totalTimeSpent,
  });
}