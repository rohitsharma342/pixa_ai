import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../services/speech_service.dart';
import '../widgets/custom_button.dart';
import '../utils/constants.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({super.key});
  
  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  late Lesson lesson;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final SpeechService _speechService = SpeechService();
  
  bool _isPlayingAudio = false;
  bool _isRecording = false;
  bool _isAnalyzing = false;
  String _recordedText = '';
  double _pronunciationScore = 0.0;
  Map<String, String> _feedback = {};
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    lesson = ModalRoute.of(context)!.settings.arguments as Lesson;
  }
  
  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
  
  Future<void> _playAudio() async {
    if (_isPlayingAudio) {
      await _audioPlayer.stop();
      setState(() {
        _isPlayingAudio = false;
      });
    } else {
      setState(() {
        _isPlayingAudio = true;
      });
      
      // Simulate audio playback since we don't have real audio URLs
      await Future.delayed(const Duration(seconds: 3));
      
      if (mounted) {
        setState(() {
          _isPlayingAudio = false;
        });
      }
    }
  }
  
  Future<void> _startRecording() async {
    try {
      final isInitialized = await _speechService.initialize();
      if (!isInitialized) {
        _showErrorDialog('Microphone permission is required for speech recognition.');
        return;
      }
      
      setState(() {
        _isRecording = true;
        _recordedText = '';
        _pronunciationScore = 0.0;
        _feedback.clear();
      });
      
      await _speechService.startListening(
        onResult: (recognizedWords) {
          setState(() {
            _recordedText = recognizedWords;
          });
        },
      );
      
    } catch (e) {
      _showErrorDialog('Failed to start recording: ${e.toString()}');
    }
  }
  
  Future<void> _stopRecording() async {
    try {
      await _speechService.stopListening();
      setState(() {
        _isRecording = false;
        _isAnalyzing = true;
      });
      
      // Analyze pronunciation
      final score = await _speechService.analyzePronunciation(
        lesson.content,
        _recordedText,
      );
      
      final feedback = _speechService.generateFeedback(score);
      
      setState(() {
        _pronunciationScore = score;
        _feedback = feedback;
        _isAnalyzing = false;
      });
      
    } catch (e) {
      setState(() {
        _isRecording = false;
        _isAnalyzing = false;
      });
      _showErrorDialog('Failed to analyze speech: ${e.toString()}');
    }
  }
  
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLessonHeader(),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildLessonContent(),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildAudioSection(),
            const SizedBox(height: AppConstants.largeSpacing),
            _buildSpeechSection(),
            if (_feedback.isNotEmpty) ...[
              const SizedBox(height: AppConstants.largeSpacing),
              _buildFeedbackSection(),
            ],
            const SizedBox(height: AppConstants.largeSpacing),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }
  
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        lesson.title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_outline),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Lesson bookmarked!'),
              ),
            );
          },
        ),
      ],
    );
  }
  
  Widget _buildLessonHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lesson.imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                child: CachedNetworkImage(
                  imageUrl: lesson.imageUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.image,
                      size: 50,
                      color: AppConstants.subtitleColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacing),
            ],
            Text(
              lesson.description,
              style: const TextStyle(
                fontSize: 16,
                color: AppConstants.subtitleColor,
              ),
            ),
            const SizedBox(height: AppConstants.spacing),
            Row(
              children: [
                _buildInfoChip(lesson.category, Icons.category),
                const SizedBox(width: 8),
                _buildInfoChip(lesson.difficulty, Icons.speed),
                const SizedBox(width: 8),
                _buildInfoChip('${lesson.duration} min', Icons.access_time),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppConstants.primaryColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppConstants.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLessonContent() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lesson Content',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppConstants.textColor,
              ),
            ),
            const SizedBox(height: AppConstants.spacing),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spacing),
              decoration: BoxDecoration(
                color: AppConstants.backgroundColor,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              child: Text(
                lesson.content,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppConstants.textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAudioSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Listen to Native Speaker',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppConstants.textColor,
              ),
            ),
            const SizedBox(height: AppConstants.spacing),
            Center(
              child: CustomButton(
                text: _isPlayingAudio ? 'Stop Audio' : 'Play Audio',
                icon: _isPlayingAudio ? Icons.stop : Icons.play_arrow,
                onPressed: _playAudio,
                isLoading: false,
                width: 200,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSpeechSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Practice Speaking',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppConstants.textColor,
              ),
            ),
            const SizedBox(height: AppConstants.spacing),
            if (_recordedText.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spacing),
                decoration: BoxDecoration(
                  color: AppConstants.backgroundColor,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'What you said:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppConstants.subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _recordedText,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppConstants.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacing),
            ],
            Center(
              child: Column(
                children: [
                  CustomButton(
                    text: _isRecording 
                        ? 'Stop Recording' 
                        : _isAnalyzing 
                            ? 'Analyzing...' 
                            : 'Start Recording',
                    icon: _isRecording ? Icons.stop : Icons.mic,
                    onPressed: _isRecording ? _stopRecording : _startRecording,
                    isLoading: _isAnalyzing,
                    backgroundColor: _isRecording ? AppConstants.errorColor : null,
                    width: 200,
                  ),
                  if (_isRecording) ...[
                    const SizedBox(height: AppConstants.spacing),
                    const Text(
                      'Listening...',
                      style: TextStyle(
                        color: AppConstants.subtitleColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFeedbackSection() {
    Color scoreColor = AppConstants.errorColor;
    if (_pronunciationScore >= 75) {
      scoreColor = AppConstants.successColor;
    } else if (_pronunciationScore >= 50) {
      scoreColor = AppConstants.warningColor;
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pronunciation Feedback',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppConstants.textColor,
              ),
            ),
            const SizedBox(height: AppConstants.spacing),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: scoreColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${_pronunciationScore.toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _feedback['level'] ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: scoreColor,
                        ),
                      ),
                      Text(
                        _feedback['message'] ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppConstants.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_feedback['tips']?.isNotEmpty == true) ...[
              const SizedBox(height: AppConstants.spacing),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spacing),
                decoration: BoxDecoration(
                  color: AppConstants.backgroundColor,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  border: Border.all(
                    color: scoreColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tips for Improvement:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppConstants.textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _feedback['tips'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: 'Practice Again',
            onPressed: () {
              setState(() {
                _recordedText = '';
                _pronunciationScore = 0.0;
                _feedback.clear();
              });
            },
            isOutlined: true,
          ),
        ),
        const SizedBox(width: AppConstants.spacing),
        Expanded(
          child: CustomButton(
            text: 'Next Lesson',
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Great job! Keep learning!'),
                  backgroundColor: AppConstants.successColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}