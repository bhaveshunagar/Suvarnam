import 'dart:io';
import 'package:video_player/video_player.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static Future<bool> validateVideoDuration(String filePath, {int maxSeconds = 20}) async {
    final controller = VideoPlayerController.file(File(filePath));
    await controller.initialize();
    final duration = controller.value.duration;
    await controller.dispose();
    return duration.inSeconds <= maxSeconds;
  }
}
