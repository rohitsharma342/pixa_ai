import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/progress_chart.dart';
import '../utils/constants.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _selectedPeriod = 'Last 4 Weeks';
  final List<String> _periods = ['Last Week', 'Last 4 Weeks', 'Last 3 Months', 'All Time'];
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProgressProvider>(context, listen: false).loadProgress();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Your Progress',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (String value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (BuildContext context) {
              return _periods.map((String period) {
                return PopupMenuItem<String>(
                  value: period,
                  child: Text(period),
                );
              }).toList();
            },
            child: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Consumer<ProgressProvider>(
        builder: (context, progressProvider, child) {
          if (progressProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacing),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(progressProvider),
                const SizedBox(height: AppConstants.largeSpacing),
                _buildScoreChart(progressProvider),
                const SizedBox(height: AppConstants.largeSpacing),
                _buildLessonsChart(progressProvider),
                const SizedBox(height: AppConstants.largeSpacing),
                _buildMilestones(progressProvider),
                const SizedBox(height: AppConstants.largeSpacing),
                _buildRecentActivity(progressProvider),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildOverviewCards(ProgressProvider progressProvider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Overall Progress',
            '${progressProvider.getOverallProgress().toInt()}%',
            Icons.trending_up,
            AppConstants.primaryColor,
          ),
        ),
        const SizedBox(width: AppConstants.spacing),
        Expanded(
          child: _buildStatCard(
            'Lessons Completed',
            '${progressProvider.getTotalLessonsCompleted()}',
            Icons.check_circle,
            AppConstants.successColor,
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '+12%',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacing),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppConstants.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.subtitleColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildScoreChart(ProgressProvider progressProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pronunciation Scores',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppConstants.textColor,
          ),
        ),
        const SizedBox(height: AppConstants.spacing),
        ProgressChart(
          weeklyProgress: progressProvider.weeklyProgress,
          chartType: 'line',
        ),
      ],
    );
  }
  
  Widget _buildLessonsChart(ProgressProvider progressProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lessons Completed per Week',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppConstants.textColor,
          ),
        ),
        const SizedBox(height: AppConstants.spacing),
        ProgressChart(
          weeklyProgress: progressProvider.weeklyProgress,
          chartType: 'bar',
        ),
      ],
    );
  }
  
  Widget _buildMilestones(ProgressProvider progressProvider) {
    final milestones = [
      {'title': 'First Lesson', 'description': 'Complete your first lesson', 'completed': true},
      {'title': 'Week Warrior', 'description': 'Complete 5 lessons in a week', 'completed': true},
      {'title': 'Pronunciation Pro', 'description': 'Achieve 90% accuracy', 'completed': false},
      {'title': 'Consistency King', 'description': 'Practice for 30 days straight', 'completed': false},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Milestones & Achievements',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppConstants.textColor,
          ),
        ),
        const SizedBox(height: AppConstants.spacing),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacing),
            child: Column(
              children: milestones.map((milestone) {
                final isCompleted = milestone['completed'] as bool;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isCompleted 
                              ? AppConstants.successColor 
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isCompleted ? Icons.check : Icons.lock_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              milestone['title'] as String,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isCompleted 
                                    ? AppConstants.textColor 
                                    : AppConstants.subtitleColor,
                              ),
                            ),
                            Text(
                              milestone['description'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                color: isCompleted 
                                    ? AppConstants.subtitleColor 
                                    : Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildRecentActivity(ProgressProvider progressProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppConstants.textColor,
          ),
        ),
        const SizedBox(height: AppConstants.spacing),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppConstants.spacing),
            itemCount: progressProvider.progressList.length.clamp(0, 5),
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final progress = progressProvider.progressList[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: _getScoreColor(progress.pronunciationScore),
                  child: Text(
                    '${progress.pronunciationScore.toInt()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  'Lesson ${progress.lessonId}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  'Completed ${_formatTimeAgo(progress.lastAccessed)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.subtitleColor,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${progress.timeSpent}min',
                    style: const TextStyle(
                      color: AppConstants.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Color _getScoreColor(double score) {
    if (score >= 80) return AppConstants.successColor;
    if (score >= 60) return AppConstants.warningColor;
    return AppConstants.errorColor;
  }
  
  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inMinutes}m ago';
    }
  }
}