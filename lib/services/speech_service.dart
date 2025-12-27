import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  
  bool get isInitialized => _isInitialized;
  bool get isListening => _speechToText.isListening;
  
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    // Request microphone permission
    final permission = await Permission.microphone.request();
    if (permission != PermissionStatus.granted) {
      return false;
    }
    
    _isInitialized = await _speechToText.initialize(
      onError: (error) => print('Speech recognition error: $error'),
      onStatus: (status) => print('Speech recognition status: $status'),
    );
    
    return _isInitialized;
  }
  
  Future<void> startListening({
    required Function(String) onResult,
    String localeId = 'en_US',
  }) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    if (!_isInitialized) {
      throw Exception('Speech recognition not initialized');
    }
    
    await _speechToText.listen(
      onResult: (result) {
        onResult(result.recognizedWords);
      },
      localeId: localeId,
      partialResults: true,
    );
  }
  
  Future<void> stopListening() async {
    await _speechToText.stop();
  }
  
  Future<double> analyzePronunciation(String targetText, String spokenText) async {
    // Simulate pronunciation analysis
    await Future.delayed(const Duration(seconds: 1));
    
    if (spokenText.isEmpty) return 0.0;
    
    // Simple similarity calculation for demo
    final targetWords = targetText.toLowerCase().split(' ');
    final spokenWords = spokenText.toLowerCase().split(' ');
    
    int matches = 0;
    for (int i = 0; i < targetWords.length && i < spokenWords.length; i++) {
      if (targetWords[i] == spokenWords[i]) {
        matches++;
      }
    }
    
    double score = (matches / targetWords.length) * 100;
    return score.clamp(0.0, 100.0);
  }
  
  Future<List<String>> getAvailableLocales() async {
    final locales = await _speechToText.locales();
    return locales.map((locale) => locale.localeId).toList();
  }
  
  Map<String, String> generateFeedback(double score) {
    if (score >= 90) {
      return {
        'level': 'Excellent',
        'message': 'Outstanding pronunciation! Keep up the great work!',
        'tips': 'You\'re doing amazingly well. Try more challenging lessons.',
      };
    } else if (score >= 75) {
      return {
        'level': 'Good',
        'message': 'Good pronunciation! Just a few areas to improve.',
        'tips': 'Focus on clarity and try to match the rhythm of native speakers.',
      };
    } else if (score >= 50) {
      return {
        'level': 'Fair',
        'message': 'You\'re getting there! Keep practicing.',
        'tips': 'Listen carefully to the audio and repeat slowly. Focus on individual sounds.',
      };
    } else {
      return {
        'level': 'Needs Improvement',
        'message': 'Don\'t worry, practice makes perfect!',
        'tips': 'Try breaking down the words into syllables and practice each part.',
      };
    }
  }
}