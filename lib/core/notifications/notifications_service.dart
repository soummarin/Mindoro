import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationsService {
  NotificationsService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'pomodoro_channel',
    'Pomodoro',
    description: 'Focus and break reminders',
    importance: Importance.high,
  );

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();
    } catch (e) {
      debugPrint('NotificationsService timezone init: $e');
    }

    if (kIsWeb) return;

    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
      );
      await _plugin.initialize(settings);

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(_channel);

      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      await _plugin
          .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      _initialized = true;
    } catch (e, st) {
      debugPrint('NotificationsService.init skipped: $e\n$st');
    }
  }

  static Future<void> playSound(String soundName) async {
    if (soundName.isEmpty) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/$soundName.wav'));
    } catch (e) {
      debugPrint('Failed to play sound: $e');
    }
  }

  static Future<void> schedulePhaseEnd({
    required DateTime when,
    required String title,
    required String body,
    int id = 9101,
  }) async {
    if (kIsWeb || !_initialized) return;
    if (when.isBefore(DateTime.now().add(const Duration(seconds: 2)))) {
      return;
    }
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(when, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
          macOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e, st) {
      debugPrint('NotificationsService.schedulePhaseEnd: $e\n$st');
    }
  }

  static Future<void> cancelScheduled() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(9101);
      await _plugin.cancel(9102);
    } catch (e) {
      debugPrint('NotificationsService.cancelScheduled: $e');
    }
  }

  static Future<void> showNow({
    required String title,
    required String body,
    int id = 9200,
    String? soundName,
  }) async {
    if (soundName != null && soundName.isNotEmpty) {
      await playSound(soundName);
    }
    if (kIsWeb || !_initialized) return;

    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
          ),
          iOS: const DarwinNotificationDetails(),
          macOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('NotificationsService.showNow: $e');
    }
  }
}
