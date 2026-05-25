import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStateService with WidgetsBindingObserver {
  AppStateService._();

  static final AppStateService instance = AppStateService._();

  static const String _onboardingDoneKey = 'onboarding_done';
  static const String _mainTabIndexKey = 'main_tab_index';
  static const String _lastLifecycleStateKey = 'last_lifecycle_state';
  static const String _lastActiveAtKey = 'last_active_at';

  Future<void> initialize() async {
    WidgetsBinding.instance.addObserver(this);
    await _saveLifecycleState('initialized');
  }

  Future<void> disposeService() async {
    WidgetsBinding.instance.removeObserver(this);
    await _saveLifecycleState('disposed');
  }

  Future<void> setOnboardingDone(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingDoneKey, value);
  }

  Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingDoneKey) ?? false;
  }

  Future<void> saveMainTabIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_mainTabIndexKey, index);
  }

  Future<int> getMainTabIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_mainTabIndexKey) ?? 2;
  }

  Future<void> _saveLifecycleState(String state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastLifecycleStateKey, state);
    await prefs.setString(_lastActiveAtKey, DateTime.now().toIso8601String());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _saveLifecycleState(state.name);
  }
}
