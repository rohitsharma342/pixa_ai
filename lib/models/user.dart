class User {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final DateTime createdAt;
  final int totalLessonsCompleted;
  final double overallProgress;
  
  User({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    required this.createdAt,
    this.totalLessonsCompleted = 0,
    this.overallProgress = 0.0,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      profileImage: json['profileImage'],
      createdAt: DateTime.parse(json['createdAt']),
      totalLessonsCompleted: json['totalLessonsCompleted'] ?? 0,
      overallProgress: json['overallProgress']?.toDouble() ?? 0.0,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'createdAt': createdAt.toIso8601String(),
      'totalLessonsCompleted': totalLessonsCompleted,
      'overallProgress': overallProgress,
    };
  }
}