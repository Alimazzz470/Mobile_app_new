import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String USER_KEY = 'user';

final sharedPreferenceProvider = Provider.autoDispose<SharedPreferencesHelper>((ref) {
  return SharedPreferencesHelper();
});

class SharedPreferencesHelper {
  static final SharedPreferencesHelper _singleton = SharedPreferencesHelper._internal();

  SharedPreferencesHelper._internal();

  factory SharedPreferencesHelper() => _singleton;

  static SharedPreferences? _preferences;

  static Future<void> init() async {
    if (_preferences != null) return;

    try {
      _preferences = await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('SharedPreferences init failed: $e');
      _preferences = null;
    }
  }

  /// Returns the shared preferences instance, or null if not yet initialized.
  /// Prefer using [tryPreferences] to avoid null checks.
  SharedPreferences? get preferences => _preferences;

  /// Returns the shared preferences instance, or null if not initialized.
  /// Use this instead of [preferences] for safe access.
  Future<SharedPreferences?> getPreferences() async {
    if (_preferences == null) {
      await init();
    }
    return _preferences;
  }

  /// Synchronized access to preferences with auto-init.
  /// Returns null if initialization fails.
  static Future<T?> withPrefs<T>(Future<T?> Function(SharedPreferences prefs) action) async {
    await init();
    final prefs = _preferences;
    if (prefs == null) return null;
    return action(prefs);
  }

  Future<void> clear() async {
    await init();
    final prefs = _preferences;
    if (prefs == null) return;

    try {
      await prefs.clear();
    } catch (e) {
      debugPrint('SharedPreferences clear failed: $e');
    }
  }
}
