// lib/services/voice_service.dart
// Uses Android's built-in SpeechRecognizer via platform channel
import 'package:flutter/services.dart';

class VoiceService {
  static const _channel = MethodChannel('com.expense_helper/voice');

  /// Start listening — returns recognized text or null
  static Future<String?> listen() async {
    try {
      final result = await _channel.invokeMethod<String>('startListening');
      return result;
    } on PlatformException catch (e) {
      print('Voice error: ${e.message}');
      return null;
    }
  }

  /// Check if speech recognition is available
  static Future<bool> isAvailable() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAvailable');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
