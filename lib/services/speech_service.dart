import 'dart:math';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService extends GetxController {
  static SpeechService get instance => Get.find();
  
  final SpeechToText _speechToText = SpeechToText();
  final RxBool _isListening = false.obs;
  final RxString _recognizedText = ''.obs;
  final RxDouble _confidence = 0.0.obs;
  final RxBool _isAvailable = false.obs;
  
  bool get isListening => _isListening.value;
  String get recognizedText => _recognizedText.value;
  double get confidence => _confidence.value;
  bool get isAvailable => _isAvailable.value;

  @override
  void onInit() {
    super.onInit();
    _initializeSpeech();
  }

  Future<void> _initializeSpeech() async {
    try {
      final available = await _speechToText.initialize(
        onStatus: (status) {
          print('Speech recognition status: $status');
          if (status == 'done' || status == 'notListening') {
            _isListening.value = false;
          }
        },
        onError: (error) {
          print('Speech recognition error: $error');
          _isListening.value = false;
        },
      );
      _isAvailable.value = available;
    } catch (e) {
      print('Error initializing speech recognition: $e');
      _isAvailable.value = false;
    }
  }

  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status == PermissionStatus.granted;
  }

  Future<void> startListening() async {
    if (!_isAvailable.value) {
      Get.snackbar('Error', 'Speech recognition not available');
      return;
    }

    final hasPermission = await requestMicrophonePermission();
    if (!hasPermission) {
      Get.snackbar('Permission Denied', 'Microphone permission is required for speech recognition');
      return;
    }

    _recognizedText.value = '';
    _confidence.value = 0.0;
    _isListening.value = true;

    await _speechToText.listen(
      onResult: (result) {
        _recognizedText.value = result.recognizedWords;
        _confidence.value = result.confidence;
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> stopListening() async {
    _isListening.value = false;
    await _speechToText.stop();
  }

  Map<String, dynamic> analyzePronunciation(String targetText, String spokenText) {
    // Simple pronunciation analysis simulation
    final targetWords = targetText.toLowerCase().split(' ');
    final spokenWords = spokenText.toLowerCase().split(' ');
    
    int correctWords = 0;
    List<String> errors = [];
    List<String> suggestions = [];
    
    for (int i = 0; i < targetWords.length && i < spokenWords.length; i++) {
      if (targetWords[i] == spokenWords[i]) {
        correctWords++;
      } else {
        errors.add('"${spokenWords[i]}" should be "${targetWords[i]}"');
        suggestions.add('Practice saying "${targetWords[i]}" slowly');
      }
    }
    
    final accuracy = targetWords.isEmpty ? 0.0 : (correctWords / targetWords.length);
    
    // Add some randomness for demo purposes
    final random = Random();
    final finalAccuracy = (accuracy * 0.8 + random.nextDouble() * 0.2).clamp(0.0, 1.0);
    
    return {
      'accuracy': finalAccuracy,
      'score': (finalAccuracy * 100).round(),
      'errors': errors,
      'suggestions': suggestions,
      'feedback': _generateFeedback(finalAccuracy),
    };
  }

  String _generateFeedback(double accuracy) {
    if (accuracy >= 0.9) {
      return 'Excellent pronunciation! Keep up the great work!';
    } else if (accuracy >= 0.7) {
      return 'Good job! Try to speak more clearly for better accuracy.';
    } else if (accuracy >= 0.5) {
      return 'Not bad! Practice the difficult words and try again.';
    } else {
      return 'Keep practicing! Listen to the audio and repeat slowly.';
    }
  }
}