import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxiapp_mobile/router/app_router.dart';
import 'package:taxiapp_mobile/shared/utils/notification_formatter.dart';

import '../../../shared/providers/common_providers.dart';

const String _androidNotificationChannelId = 'high_importance_channel';
const String _androidNotificationChannelName = 'SparTrans alerts';
const String _androidNotificationChannelDescription =
    'Time tracking, tasks, chat, leave and vehicle updates.';

final localNotificationServiceProvider =
    Provider.autoDispose<LocalNotificationService>((ref) {
  return LocalNotificationService(
    flutterLocalNotificationsPlugin:
        ref.watch(localNotificationsPluginProvider),
  );
});

class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  LocalNotificationService({
    required FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
  }) : _flutterLocalNotificationsPlugin = flutterLocalNotificationsPlugin {
    _init();
  }

  Future<void> _init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: false,
      requestBadgePermission: false,
      requestAlertPermission: false,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveBackgroundNotificationResponse:
          onDidReceiveBackgroundNotificationResponse,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );
  }

  final AndroidNotificationDetails _androidNotificationDetails =
      const AndroidNotificationDetails(
    _androidNotificationChannelId,
    _androidNotificationChannelName,
    channelDescription: _androidNotificationChannelDescription,
    playSound: true,
    priority: Priority.high,
    importance: Importance.high,
  );

  final DarwinNotificationDetails _iosNotificationDetails =
      const DarwinNotificationDetails(
    sound: "default",
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  Future<void> showNotifications(RemoteMessage message) async {
    String localizedTitle =
        mapBackendKeyToLocaleKey(message.notification?.titleLocKey ?? '');

    String localizedBody =
        mapBackendKeyToLocaleKey(message.notification?.bodyLocKey ?? '');

    final notificationId = (message.messageId ??
                message.data['id']?.toString() ??
                DateTime.now().microsecondsSinceEpoch.toString())
            .hashCode &
        0x7fffffff;

    await _flutterLocalNotificationsPlugin.show(
      notificationId,
      localizedTitle.tr(),
      localizedBody.tr(
        args: message.notification?.bodyLocArgs,
      ),
      NotificationDetails(
          android: _androidNotificationDetails, iOS: _iosNotificationDetails),
      payload: message.data['link'],
    );
  }

  Future<void> cancelNotifications(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
}

void onDidReceiveBackgroundNotificationResponse(details) {
  //handle your logic here
  debugPrint("onDidReceiveBackgroundNotificationResponse: $details");
}

void onDidReceiveNotificationResponse(NotificationResponse details) {
  var context = rootNavigatorKey.currentContext;
  if (context == null) return;

  if (details.payload == null || details.payload!.isEmpty) return;
  context.go(details.payload!);
}
