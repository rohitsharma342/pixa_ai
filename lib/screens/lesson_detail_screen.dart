import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/custom_button.dart';
import '../widgets/audio_player_widget.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/lesson_service.dart';
import '../services/speech_service.dart';
import '../models/lesson.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({Key? key}) : super(key: key);

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  final SpeechService _speechService = Get.put(SpeechService());
  Lesson? _lesson;
  Map<String, dynamic>? _feedback;
  bool _isRecording = false;
  String _selectedPhrase = '';

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  void _loadLesson() {
    final lessonId = Get.arguments as String?;
    if (lessonId != null) {
      _lesson = LessonService.instance.getLessonById(lessonId);
      setState(() {});
    }
  }

  Future<void> _startRecording(String targetPhrase) async {
    setState(() {
      _selectedPhrase = targetPhrase;
      _isRecording = true;
      _feedback = null;
    });

    try {
      await _speechService.startListening();
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
      Get.snackbar(
        'Error',
        'Failed to start recording: $e',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _stopRecording() async {
    setState(() {
      _isRecording = false;
    });

    await _speechService.stopListening();

    if (_speechService.recognizedText.isNotEmpty) {
      final analysis = _speechService.analyzePronunciation(
        _selectedPhrase,
        _speechService.recognizedText,
      );
      
      setState(() {
        _feedback = analysis;
      });
    } else {
      Get.snackbar(
        'No Speech Detected',
        'Please try speaking more clearly',
        backgroundColor: AppColors.warning,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lesson == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_lesson!.title),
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
            _buildLessonHeader(),
            const SizedBox(height: 24),
            _buildLessonContent(),
            const SizedBox(height: 24),
            _buildAudioSection(),
            const SizedBox(height: 24),
            _buildPracticeSection(),
            if (_feedback != null) ...<Widget>[
              const SizedBox(height: 24),
              _buildFeedbackSection(),
            ],
            const SizedBox(height: 32),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonHeader() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppConstants.defaultRadius),
              topRight: Radius.circular(AppConstants.defaultRadius),
            ),
            child: Image.network(
              _lesson!.image,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: AppColors.background,
                  child: const Icon(
                    Icons.image,
                    size: 80,
                    color: AppColors.textHint,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _lesson!.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _lesson!.description,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildInfoChip(_lesson!.category, AppColors.primary),
                    const SizedBox(width: 8),
                    _buildInfoChip(_lesson!.difficulty, AppColors.secondary),
                    const Spacer(),
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _lesson!.duration,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonContent() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lesson Content',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _lesson!.content,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioSection() {
    return AudioPlayerWidget(
      audioUrl: _lesson!.audioUrl,
      text: _lesson!.keyPhrases.isNotEmpty 
          ? _lesson!.keyPhrases.first 
          : 'Practice pronunciation',
    );
  }

  Widget _buildPracticeSection() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Practice Speaking',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose a phrase to practice:',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 12),
            ...(_lesson!.keyPhrases.isNotEmpty 
                ? _lesson!.keyPhrases 
                : ['Practice pronunciation']
            ).map((phrase) => _buildPhraseCard(phrase)),
          ],
        ),
      ),
    );
  }

  Widget _buildPhraseCard(String phrase) {
    final isSelected = phrase == _selectedPhrase;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                phrase,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? AppColors.primary : AppColors.textDark,
                ),
              ),
            ),
            Obx(() {
              return IconButton(
                onPressed: _speechService.isListening && isSelected
                    ? _stopRecording
                    : () => _startRecording(phrase),
                icon: Icon(
                  _speechService.isListening && isSelected
                      ? Icons.stop_circle
                      : Icons.mic_none,
                  color: _speechService.isListening && isSelected
                      ? AppColors.error
                      : AppColors.primary,
                  size: 28,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackSection() {
    final feedback = _feedback!;
    final score = feedback['score'] as int;
    final accuracy = feedback['accuracy'] as double;
    final feedbackText = feedback['feedback'] as String;
    final errors = feedback['errors'] as List<String>;
    final suggestions = feedback['suggestions'] as List<String>;
    
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Pronunciation Feedback',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getScoreColor(accuracy),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$score%',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: accuracy,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(_getScoreColor(accuracy)),
            ),
            const SizedBox(height: 16),
            Text(
              feedbackText,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textDark,
              ),
            ),
            if (errors.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              const Text(
                'Areas to improve:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              ...errors.map((error) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '• $error',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
              )),
            ],
            if (suggestions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              const Text(
                'Suggestions:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              ...suggestions.map((suggestion) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '• $suggestion',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: 'Back to Lessons',
            onPressed: () => Get.back(),
            isOutlined: true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CustomButton(
            text: 'Next Lesson',
            onPressed: () {
              Get.snackbar(
                'Coming Soon',
                'Next lesson feature will be available soon',
                backgroundColor: AppColors.primary,
                colorText: Colors.white,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Color _getScoreColor(double accuracy) {
    if (accuracy >= 0.8) return AppColors.success;
    if (accuracy >= 0.6) return AppColors.warning;
    return AppColors.error;
  }
}