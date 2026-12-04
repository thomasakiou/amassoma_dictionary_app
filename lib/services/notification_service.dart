import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/dictionary_entry.dart';

class NotificationService {
  NotificationService({
    this.enabled = true,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin;

  static const prefEnabledKey = 'wotd_notifications_enabled';
  static const prefInitialPromptDoneKey = 'wotd_initial_prompt_done';
  static const prefLastPromptMsKey = 'wotd_last_prompt_ms';
  static const reminderInterval = Duration(days: 2);

  static const _channelId = 'word_of_the_day';
  static const _channelName = 'Word of the Day';
  static const _channelDescription =
      'Daily Amassoma Word of the Day at 12:00 AM';
  static const _baseNotificationId = 1000;
  static const _scheduledDays = 7;

  final bool enabled;
  final FlutterLocalNotificationsPlugin? _plugin;

  bool _initialized = false;

  FlutterLocalNotificationsPlugin get _instance =>
      _plugin ?? FlutterLocalNotificationsPlugin();

  Future<void> initialize({
    void Function(String? payload)? onTapNotification,
  }) async {
    if (!enabled || _initialized || kIsWeb) return;
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _instance.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        onTapNotification?.call(response.payload);
      },
    );

    _initialized = true;
  }

  Future<bool> areSystemNotificationsEnabled() async {
    if (!enabled || kIsWeb) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _instance.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.areNotificationsEnabled() ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _instance.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final permissions = await ios?.checkPermissions();
      return permissions?.isEnabled ?? false;
    }
    return true;
  }

  Future<bool> requestSystemPermission() async {
    if (!enabled || kIsWeb) return false;
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _instance.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _instance.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  static bool shouldPromptReminder(
    SharedPreferences prefs, {
    DateTime? now,
    Duration interval = reminderInterval,
  }) {
    if (prefs.getBool(prefInitialPromptDoneKey) != true) {
      return true;
    }
    final lastPromptMs = prefs.getInt(prefLastPromptMsKey);
    if (lastPromptMs == null) return true;
    final current = now ?? DateTime.now();
    return current.millisecondsSinceEpoch - lastPromptMs >=
        interval.inMilliseconds;
  }

  Future<void> markPromptShown(
    SharedPreferences prefs, {
    required bool userEnabled,
  }) async {
    await prefs.setBool(prefInitialPromptDoneKey, true);
    await prefs.setBool(prefEnabledKey, userEnabled);
    await prefs.setInt(
      prefLastPromptMsKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> cancelScheduledWords() async {
    if (!enabled || kIsWeb) return;
    await initialize();
    for (var i = 0; i <= _scheduledDays; i++) {
      await _instance.cancel(id: _baseNotificationId + i);
    }
  }

  Future<void> scheduleDailyWordsOfTheDay(
    List<DictionaryEntry> sortedEntries,
  ) async {
    if (!enabled || kIsWeb || sortedEntries.isEmpty) return;
    await initialize();
    await cancelScheduledWords();

    final now = DateTime.now();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (var offset = 1; offset <= _scheduledDays; offset++) {
      final targetDate = DateTime(now.year, now.month, now.day + offset, 0, 0);
      final dayOfYear =
          targetDate.difference(DateTime(targetDate.year, 1, 1)).inDays;
      final entry = sortedEntries[dayOfYear % sortedEntries.length];
      final phonetic = entry.pronunciation?.trim();
      final body = (phonetic != null && phonetic.isNotEmpty)
          ? '$phonetic — ${entry.translation}'
          : entry.translation;

      await _instance.zonedSchedule(
        id: _baseNotificationId + offset - 1,
        title: 'Word of the Day: ${entry.word}',
        body: body,
        scheduledDate: tz.TZDateTime.from(targetDate, tz.UTC),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: entry.id,
        matchDateTimeComponents:
            offset == _scheduledDays ? DateTimeComponents.time : null,
      );
    }
  }
}
