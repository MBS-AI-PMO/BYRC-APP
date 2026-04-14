import 'package:flutter/material.dart';

class SplashProvider extends ChangeNotifier {
  bool _isSplashFinished = false;
  bool get isSplashFinished => _isSplashFinished;

  Future<void> startSplash(BuildContext context) async {
    // Wait for 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    _isSplashFinished = true;
    notifyListeners();
  }
}
