import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/progress_chart.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/auth_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _selectedTimeRange = 'Week';
  final List<String> _timeRanges = ['Week', 'Month', 'Year'];
  
  // Sample progress data
  final List<double> _weeklyScores = [75, 82, 78, 85, 90, 88, 92];
  final List<double> _monthlyScores = [78, 82, 85, 88];
  final List<double> _yearlyScores = [70, 75, 80, 85, 88, 90, 92, 89, 91, 93, 95, 96];
  
  final List<Map<String, dynamic>> _achievements = [
    {
      'title': 'First Lesson Completed',
      'description': 'Completed your first lesson',
      'icon': Icons.school,
      'color': AppColors.success,
      'date': 'March 15, 2024',
      'earned': true,
    },
    {
      'title': 'Pronunciation Pro',
      'description': 'Achieved 90% accuracy in pronunciation',
      'icon': Icons.record_voice_over,
      'color': AppColors.primary,
      'date': 'March 18, 2024',
      'earned': true,
    },
    {
      'title': 'Vocabulary Master',
      'description': 'Learn 100 new words',
      'icon': Icons.library_books,
      'color': AppColors.warning,
      'date': 'Coming soon',
      'earned': false,
    },
    {
      'title': 'Grammar Genius',
      'description': 'Complete all grammar lessons',
      'icon': Icons.auto_fix_high,
      'color': AppColors.secondary,
      'date': 'Coming soon',
      'earned': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Your Progress'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOverviewCards(),
            const SizedBox(height: 24),
            _buildProgressChart(),
            const SizedBox(height: 24),
            _buildAchievements(),
            const SizedBox(height: 24),
            _buildLessonProgress(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCards() {
    final user = AuthService.instance.currentUser;
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Lessons\nCompleted',
            '${user?.totalLessonsCompleted ?? 0}',
            Icons.check_circle,
            AppColors.success,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Average\nScore',
            '87%',
            Icons.trending_up,
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Study\nStreak',
            '7 days',
            Icons.local_fire_department,
            AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Performance',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                value: _selectedTimeRange,
                underline: const SizedBox.shrink(),
                items: _timeRanges.map((range) {
                  return DropdownMenuItem(
                    value: range,
                    child: Text(range),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTimeRange = value!;
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ProgressChart(
          weeklyScores: _getScoresForTimeRange(),
          title: 'Accuracy Score Over Time',
        ),
      ],
    );
  }

  Widget _buildAchievements() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Achievements',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          itemCount: _achievements.length,
          itemBuilder: (context, index) {
            final achievement = _achievements[index];
            return _buildAchievementCard(achievement);
          },
        ),
      ],
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement) {
    final isEarned = achievement['earned'] as bool;
    
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          color: isEarned ? Colors.white : AppColors.background,
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isEarned 
                    ? achievement['color'] 
                    : AppColors.textHint.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                achievement['icon'],
                size: 24,
                color: isEarned ? Colors.white : AppColors.textHint,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              achievement['title'],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isEarned ? AppColors.textDark : AppColors.textLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              achievement['description'],
              style: TextStyle(
                fontSize: 12,
                color: isEarned ? AppColors.textLight : AppColors.textHint,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              achievement['date'],
              style: TextStyle(
                fontSize: 10,
                color: isEarned ? AppColors.textLight : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonProgress() {
    final lessons = [
      {'name': 'Basic Greetings', 'progress': 1.0, 'score': 92},
      {'name': 'Numbers 1-20', 'progress': 1.0, 'score': 88},
      {'name': 'Present Tense', 'progress': 0.7, 'score': 75},
      {'name': 'Ordering Food', 'progress': 0.3, 'score': 0},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lesson Progress',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: AppConstants.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: Column(
            children: lessons.asMap().entries.map((entry) {
              final index = entry.key;
              final lesson = entry.value;
              final isLast = index == lessons.length - 1;
              
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: isLast ? null : const Border(
                    bottom: BorderSide(color: AppColors.border),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson['name'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: lesson['progress'] as double,
                            backgroundColor: AppColors.border,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${((lesson['progress'] as double) * 100).toInt()}% completed',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    if ((lesson['progress'] as double) == 1.0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${lesson['score']}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textHint,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'In Progress',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<double> _getScoresForTimeRange() {
    switch (_selectedTimeRange) {
      case 'Month':
        return _monthlyScores;
      case 'Year':
        return _yearlyScores;
      default:
        return _weeklyScores;
    }
  }
}