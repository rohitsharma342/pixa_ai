import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/lesson_provider.dart';
import '../widgets/lesson_card.dart';
import '../utils/constants.dart';
import '../utils/app_routes.dart';
import '../models/lesson.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  int _selectedBottomNavIndex = 0;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LessonProvider>(context, listen: false).loadLessons();
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedBottomNavIndex = index;
    });
    
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.progress);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.settings);
        break;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(user?.name ?? 'User'),
      body: Consumer<LessonProvider>(
        builder: (context, lessonProvider, child) {
          if (lessonProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(lessonProvider),
                _buildCategoryTabs(lessonProvider),
                _buildProgressSummary(user),
                _buildRecommendedSection(lessonProvider),
                _buildAllLessonsSection(lessonProvider),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }
  
  PreferredSizeWidget _buildAppBar(String userName) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, $userName!',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppConstants.textColor,
            ),
          ),
          const Text(
            'Ready to learn today?',
            style: TextStyle(
              fontSize: 14,
              color: AppConstants.subtitleColor,
            ),
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: const Icon(
                Icons.notifications_outlined,
                color: AppConstants.textColor,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifications feature coming soon!'),
                  ),
                );
              },
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppConstants.errorColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                constraints: const BoxConstraints(
                  minWidth: 14,
                  minHeight: 14,
                ),
                child: const Text(
                  '3',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildSearchBar(LessonProvider lessonProvider) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search lessons...',
          prefixIcon: const Icon(Icons.search, color: AppConstants.subtitleColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (value) {
          lessonProvider.setSearchQuery(value);
        },
      ),
    );
  }
  
  Widget _buildCategoryTabs(LessonProvider lessonProvider) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallSpacing),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing),
        itemCount: AppConstants.categories.length,
        itemBuilder: (context, index) {
          final category = AppConstants.categories[index];
          final isSelected = lessonProvider.selectedCategory == category;
          
          return Container(
            margin: const EdgeInsets.only(right: AppConstants.smallSpacing),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                lessonProvider.setCategory(category);
              },
              backgroundColor: Colors.white,
              selectedColor: AppConstants.primaryColor.withOpacity(0.1),
              checkmarkColor: AppConstants.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? AppConstants.primaryColor : AppConstants.textColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildProgressSummary(user) {
    return Container(
      margin: const EdgeInsets.all(AppConstants.spacing),
      padding: const EdgeInsets.all(AppConstants.spacing),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppConstants.primaryColor,
            AppConstants.primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Progress',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildProgressItem(
                  'Lessons\nCompleted',
                  '${user?.totalLessonsCompleted ?? 0}',
                ),
              ),
              Expanded(
                child: _buildProgressItem(
                  'Overall\nProgress',
                  '${(user?.overallProgress ?? 0).toInt()}%',
                ),
              ),
              Expanded(
                child: _buildProgressItem(
                  'Current\nStreak',
                  '7 days',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildProgressItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildRecommendedSection(LessonProvider lessonProvider) {
    final recommendedLessons = lessonProvider.getRecommendedLessons();
    
    if (recommendedLessons.isEmpty) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(AppConstants.spacing),
          child: Text(
            'Recommended for You',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppConstants.textColor,
            ),
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing),
            itemCount: recommendedLessons.length,
            itemBuilder: (context, index) {
              final lesson = recommendedLessons[index];
              return Container(
                width: 300,
                margin: const EdgeInsets.only(right: AppConstants.spacing),
                child: LessonCard(
                  lesson: lesson,
                  onTap: () => _navigateToLessonDetail(lesson),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildAllLessonsSection(LessonProvider lessonProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppConstants.spacing),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'All Lessons',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textColor,
                ),
              ),
              Text(
                '${lessonProvider.lessons.length} lessons',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppConstants.subtitleColor,
                ),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: lessonProvider.lessons.length,
          itemBuilder: (context, index) {
            final lesson = lessonProvider.lessons[index];
            return LessonCard(
              lesson: lesson,
              onTap: () => _navigateToLessonDetail(lesson),
            );
          },
        ),
      ],
    );
  }
  
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedBottomNavIndex,
      onTap: _onBottomNavTapped,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppConstants.primaryColor,
      unselectedItemColor: AppConstants.subtitleColor,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.trending_up_outlined),
          activeIcon: Icon(Icons.trending_up),
          label: 'Progress',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings_outlined),
          activeIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }
  
  void _navigateToLessonDetail(Lesson lesson) {
    Navigator.pushNamed(
      context,
      AppRoutes.lessonDetail,
      arguments: lesson,
    );
  }
}