class Progress {
  final String id;
  final String userId;
  final String lessonId;
  final double completionPercentage;
  final int attempts;
  final double accuracyScore;
  final DateTime lastAttempt;
  final List<String> weakAreas;
  final List<String> strengths;

  Progress({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.completionPercentage,
    this.attempts = 0,
    this.accuracyScore = 0.0,
    required this.lastAttempt,
    this.weakAreas = const [],
    this.strengths = const [],
  });

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      id: json['id'],
      userId: json['userId'],
      lessonId: json['lessonId'],
      completionPercentage: (json['completionPercentage'] ?? 0.0).toDouble(),
      attempts: json['attempts'] ?? 0,
      accuracyScore: (json['accuracyScore'] ?? 0.0).toDouble(),
      lastAttempt: DateTime.parse(json['lastAttempt']),
      weakAreas: List<String>.from(json['weakAreas'] ?? []),
      strengths: List<String>.from(json['strengths'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'lessonId': lessonId,
      'completionPercentage': completionPercentage,
      'attempts': attempts,
      'accuracyScore': accuracyScore,
      'lastAttempt': lastAttempt.toIso8601String(),
      'weakAreas': weakAreas,
      'strengths': strengths,
    };
  }
}