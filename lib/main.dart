import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'firebase_options.dart';
import 'head.dart';
import 'shared/utils/shared_preferences.dart';
import 'translations/codegen_loader.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EasyLocalization.ensureInitialized();
  await ScreenUtil.ensureScreenSize();

  try {
    await SharedPreferencesHelper.init();
  } catch (e) {
    debugPrint('Shared preferences bootstrap failed: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize Firebase App Check for security
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.playIntegrity,
      appleProvider: AppleProvider.appAttest,
    );

    if (!kDebugMode) {
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    }
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  String link = '';
  try {
    var initMsg = await FirebaseMessaging.instance.getInitialMessage();
    link = initMsg?.data['link'] ?? '';
  } catch (e) {
    debugPrint('Failed to get initial message: $e');
  }

  final child = Head(link.isNotEmpty ? link : null);

  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: const [
          Locale('en', ''),
          Locale('de', ''),
        ],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', ''),
        assetLoader: const CodegenLoader(),
        child: child,
      ),
    ),
  );
}
