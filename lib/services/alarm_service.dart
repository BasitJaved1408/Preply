import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import '../models/gym_day.dart';
import '../models/reminder_item.dart';
import 'storage_service.dart';

class AlarmService {
  /// Initialize the native Android alarm engine (also restores alarms after reboot)
  static Future<void> init() async {
    await Alarm.init();
  }

  /// Schedule a single real alarm
  static Future<void> scheduleAlarm({
    required int alarmId,
    required DateTime dateTime,
    required String title,
    required String body,
  }) async {
    // Ignore past timestamps
    if (dateTime.isBefore(DateTime.now())) return;

    final ringtonePath = StorageService.selectedRingtone;

    final alarmSettings = AlarmSettings(
      id: alarmId,
      dateTime: dateTime,
      assetAudioPath: ringtonePath,
      loopAudio: true,
      vibrate: true,
      volume: 1.0,
      fadeDuration: 2.0,
      warningNotificationOnKill: defaultTargetPlatform == TargetPlatform.android,
      androidFullScreenIntent: true,
      notificationSettings: NotificationSettings(
        title: title,
        body: body,
        stopButton: 'Dismiss',
        icon: 'ic_launcher',
      ),
    );

    await Alarm.set(alarmSettings: alarmSettings);
  }

  /// Schedule a list of multiple reminders attached to an item
  static Future<void> scheduleMultipleReminders({
    required List<ReminderItem> reminders,
    required String title,
    required String subtitle,
  }) async {
    for (final reminder in reminders) {
      if (reminder.isEnabled && reminder.dateTime.isAfter(DateTime.now())) {
        await scheduleAlarm(
          alarmId: reminder.alarmId,
          dateTime: reminder.dateTime,
          title: title,
          body: '$subtitle • ${reminder.label}',
        );
      } else {
        await Alarm.stop(reminder.alarmId);
      }
    }
  }

  /// Cancel a list of reminders when an item is deleted or completed
  static Future<void> cancelMultipleReminders(
      List<ReminderItem> reminders) async {
    for (final reminder in reminders) {
      await Alarm.stop(reminder.alarmId);
    }
  }

  /// Automatically schedule weekly Gym alarm 2 HOURS BEFORE workout time
  static Future<void> syncGymDayAlarms(GymDay day) async {
    // Cancel existing auto 2-hour alarm first
    await Alarm.stop(day.autoTwoHourAlarmId);

    if (!day.isRestDay) {
      final nextWorkoutDateTime =
          _nextOccurrenceOfWeekday(day.weekday, day.gymHour, day.gymMinute);
      final twoHoursBefore =
          nextWorkoutDateTime.subtract(const Duration(hours: 2));

      // If 2 hours before today's gym time already passed, schedule for next week
      final scheduledTime = twoHoursBefore.isAfter(DateTime.now())
          ? twoHoursBefore
          : twoHoursBefore.add(const Duration(days: 7));

      final formattedGymTime =
          '${day.gymHour.toString().padLeft(2, '0')}:${day.gymMinute.toString().padLeft(2, '0')}';

      await scheduleAlarm(
        alarmId: day.autoTwoHourAlarmId,
        dateTime: scheduledTime,
        title: 'Gym in 2 Hours: ${day.workoutName}',
        body: '${day.dayName} session at $formattedGymTime • Time to prep!',
      );
    }

    // Also sync any extra custom reminders added to that gym day
    await scheduleMultipleReminders(
      reminders: day.extraReminders,
      title: 'Gym Reminder: ${day.workoutName}',
      subtitle: day.dayName,
    );
  }

  /// Finds the next DateTime matching the target weekday (1=Mon..7=Sun) and time
  static DateTime _nextOccurrenceOfWeekday(
      int targetWeekday, int hour, int minute) {
    final now = DateTime.now();
    int daysUntil = (targetWeekday - now.weekday + 7) % 7;
    DateTime candidate =
        DateTime(now.year, now.month, now.day, hour, minute).add(
      Duration(days: daysUntil),
    );
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }

  /// Trigger an immediate test alarm (fires in 3 seconds)
  static Future<void> triggerTestAlarm() async {
    await scheduleAlarm(
      alarmId: 999999,
      dateTime: DateTime.now().add(const Duration(seconds: 3)),
      title: 'Preply Test Alarm',
      body: 'Full-screen alarm, loud ringtone & vibration active!',
    );
  }

  /// Dismiss an active ringing alarm
  static Future<void> dismissAlarm(int id) async {
    await Alarm.stop(id);
  }

  /// Snooze an active ringing alarm by the configured snooze duration
  static Future<void> snoozeAlarm(AlarmSettings currentAlarm) async {
    final snoozeMins = StorageService.snoozeMinutes;
    await Alarm.stop(currentAlarm.id);
    await scheduleAlarm(
      alarmId: currentAlarm.id,
      dateTime: DateTime.now().add(Duration(minutes: snoozeMins)),
      title: currentAlarm.notificationSettings.title,
      body: 'Snoozed ($snoozeMins min) • ${currentAlarm.notificationSettings.body}',
    );
  }

  /// Reschedule all active alarms across the entire app (called on launch & after edits)
  static Future<void> rescheduleAllActiveAlarms() async {
    final academics = StorageService.loadAcademics();
    for (final item in academics) {
      if (!item.isDone) {
        await scheduleMultipleReminders(
          reminders: item.reminders,
          title:
              '${item.type.name.toUpperCase()}: ${item.subject}',
          subtitle: item.topics,
        );
      }
    }

    final practiceList = StorageService.loadPractice();
    for (final item in practiceList) {
      if (!item.isDone) {
        await scheduleMultipleReminders(
          reminders: item.reminders,
          title: 'Practice: ${item.subject}',
          subtitle: '${item.topic} — ${item.whatToPractice}',
        );
      }
    }

    final hobbies = StorageService.loadHobbies();
    for (final hobby in hobbies) {
      await scheduleMultipleReminders(
        reminders: hobby.reminders,
        title: 'Hobby Time: ${hobby.name}',
        subtitle: hobby.notes.isEmpty ? 'Time for your hobby!' : hobby.notes,
      );
    }

    final gymPlan = StorageService.loadGymPlan();
    for (final day in gymPlan) {
      await syncGymDayAlarms(day);
    }

    final todos = StorageService.loadTodos();
    for (final todo in todos) {
      if (!todo.isCompleted) {
        await scheduleMultipleReminders(
          reminders: todo.reminders,
          title: 'To-Do: ${todo.title}',
          subtitle: 'Priority: ${todo.priority.name.toUpperCase()}',
        );
      }
    }

    final watchlist = StorageService.loadWatchlist();
    for (final watch in watchlist) {
      await scheduleMultipleReminders(
        reminders: watch.reminders,
        title: 'Watchlist: ${watch.title}',
        subtitle: watch.mediaType.name.toUpperCase(),
      );
    }
  }
}
