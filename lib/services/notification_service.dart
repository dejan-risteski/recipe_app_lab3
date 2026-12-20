import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../screens/meal_detail_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  static const _dailyId = 1;
  static const _topic = 'daily_recipe';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _localReady = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe_channel',
      'Recept na denot',
      channelDescription: 'Dnevno potsetuvanje za random recept',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Brza inicijalizacija za lokalni notifikacii (bezbedno se povikuva poveke pati)
  Future<void> initLocal() async {
    if (_localReady) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Skopje'));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (_) => _openRandomRecipe(),
    );
    _localReady = true;
  }

  /// FCM, dozvola i podrazbrano zakazuvanje (se povikuva posle runApp)
  Future<void> initPush() async {
    await initLocal();

    try {
      final fcm = FirebaseMessaging.instance;
      await fcm.requestPermission();
      await fcm.subscribeToTopic(_topic);
      final token = await fcm.getToken();
      debugPrint('FCM token: $token');

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen((_) => _openRandomRecipe());
      if (await fcm.getInitialMessage() != null) _openRandomRecipe();
    } catch (e) {
      debugPrint('FCM greska: $e');
    }

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) _openRandomRecipe();

    final pending = await _plugin.pendingNotificationRequests();
    if (!pending.any((p) => p.id == _dailyId)) {
      await scheduleDaily(12, 0);
    }
  }

  Future<void> scheduleDaily(int hour, int minute) async {
    await initLocal();
    final when = _nextInstance(hour, minute);
    debugPrint('Zakazano za: $when (zona: ${tz.local.name})');
    await _plugin.zonedSchedule(
      id: _dailyId,
      title: 'Recept na denot',
      body: 'Otvori ja aplikacijata i otkrij nov random recept!',
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDaily() async {
    await initLocal();
    await _plugin.cancel(id: _dailyId);
  }

  Future<void> showTest() async {
    await initLocal();
    try {
      await _plugin.show(
        id: 99,
        title: 'Recept na denot',
        body: 'Test notifikacija. Klikni za random recept!',
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Greska pri show: $e');
    }
  }

  tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (date.isBefore(now)) date = date.add(const Duration(days: 1));
    return date;
  }

  void _onForegroundMessage(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _plugin.show(
      id: n.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: _details,
    );
  }

  void _openRandomRecipe([int attempt = 0]) {
    final nav = navigatorKey.currentState;
    if (nav == null) {
      if (attempt < 10) {
        Future.delayed(
          const Duration(milliseconds: 500),
          () => _openRandomRecipe(attempt + 1),
        );
      }
      return;
    }
    nav.push(
      MaterialPageRoute(builder: (_) => const MealDetailScreen(random: true)),
    );
  }
}
