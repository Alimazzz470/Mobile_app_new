import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/exceptions/no_stored_token_exception.dart';
import '../models/token_model.dart';

class TokenDataSource {
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
    ),
  );

  static const String _tokenKey = "token";

  Future<void> save(TokenModel token) async {
    final value = jsonEncode(token.toJson);

    try {
      if (_shouldUseAndroidSharedPreferences()) {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString(_tokenKey, value);
        return;
      }

      await _storage.write(key: _tokenKey, value: value);
    } catch (_, s) {
      Error.throwWithStackTrace(Exception("Could not write key"), s);
    }
  }

  Future<TokenModel> get() async {
    try {
      if (_shouldUseAndroidSharedPreferences()) {
        final preferences = await SharedPreferences.getInstance();
        final data = preferences.getString(_tokenKey);
        if (data == null) {
          throw const NoStoredTokenException();
        }

        return TokenModel.fromJson(jsonDecode(data));
      }

      final data = await _storage.read(key: _tokenKey);

      if (data == null) {
        throw const NoStoredTokenException();
      }

      return TokenModel.fromJson(jsonDecode(data));
    } on NoStoredTokenException {
      rethrow;
    } catch (_) {
      await _clearCorruptedToken();
      throw const NoStoredTokenException();
    }
  }

  Future<void> clear() async {
    try {
      if (_shouldUseAndroidSharedPreferences()) {
        final preferences = await SharedPreferences.getInstance();
        await preferences.remove(_tokenKey);
        return;
      }

      var hasKey = await _storage.containsKey(key: _tokenKey);
      if (!hasKey) return;

      await _storage.delete(key: _tokenKey);
    } catch (_, s) {
      Error.throwWithStackTrace(Exception("Could not delete key"), s);
    }
  }

  bool _shouldUseAndroidSharedPreferences() {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Future<void> _clearCorruptedToken() async {
    if (_shouldUseAndroidSharedPreferences()) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_tokenKey);
      return;
    }

    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {
      try {
        await _storage.deleteAll();
      } catch (_) {
        // Ignore cleanup failures and allow the app to fall back to login.
      }
    }
  }
}
