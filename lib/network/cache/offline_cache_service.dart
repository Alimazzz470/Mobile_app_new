import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final offlineCacheProvider = Provider<OfflineCacheService>((ref) {
  return OfflineCacheService();
});

class OfflineCacheService {
  static const String _cachePrefix = 'offline_cache_';
  static const Duration _defaultExpiry = Duration(hours: 1);

  Future<void> cache(String key, dynamic data, {Duration? expiry}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'data': jsonEncode(data),
        'timestamp': DateTime.now().toIso8601String(),
        'expiryMinutes': (expiry ?? _defaultExpiry).inMinutes,
      };
      await prefs.setString('$_cachePrefix$key', jsonEncode(cacheData));
    } catch (e) {
      debugPrint('Cache write error: $e');
    }
  }

  Future<dynamic?> get(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('$_cachePrefix$key');
      if (cached == null) return null;

      final cacheData = jsonDecode(cached);
      final timestamp = DateTime.parse(cacheData['timestamp']);
      final expiryMinutes = cacheData['expiryMinutes'] ?? 60;
      final expiry = Duration(minutes: expiryMinutes);

      if (DateTime.now().isAfter(timestamp.add(expiry))) {
        await invalidate(key);
        return null;
      }

      return jsonDecode(cacheData['data']);
    } catch (e) {
      debugPrint('Cache read error: $e');
      return null;
    }
  }

  Future<void> invalidate(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_cachePrefix$key');
  }

  Future<void> invalidateAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(_cachePrefix)) {
        await prefs.remove(key);
      }
    }
  }

  Future<bool> hasValidCache(String key) async {
    final data = await get(key);
    return data != null;
  }
}

class CacheInterceptor {
  final OfflineCacheService cache;
  final List<String> cacheableMethods = ['GET'];
  final List<String> cacheablePaths = [
    '/auth/me',
    '/users/me/get-user-details',
    '/timeTrackings/status',
    '/vehicles/vehicle-types',
  ];

  CacheInterceptor({required this.cache});

  bool shouldCache(String path, String method) {
    return cacheableMethods.contains(method) &&
        cacheablePaths.any((p) => path.startsWith(p));
  }
}
