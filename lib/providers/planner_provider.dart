import 'package:flutter/material.dart';
import '../models/academic_item.dart';
import '../models/gym_day.dart';
import '../models/hobby_item.dart';
import '../models/practice_item.dart';
import '../models/reminder_item.dart';
import '../models/todo_item.dart';
import '../models/watch_item.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';

class NextReminderSummary {
  final String title;
  final String category;
  final DateTime dateTime;

  NextReminderSummary({
    required this.title,
    required this.category,
    required this.dateTime,
  });
}

class PlannerProvider extends ChangeNotifier {
  List<AcademicItem> _academics = [];
  List<PracticeItem> _practice = [];
  List<HobbyItem> _hobbies = [];
  List<GymDay> _gymPlan = [];
  List<TodoItem> _todos = [];
  List<WatchItem> _watchlist = [];

  PlannerProvider() {
    loadAll();
  }

  List<AcademicItem> get academics => _academics;
  List<PracticeItem> get practice => _practice;
  List<HobbyItem> get hobbies => _hobbies;
  List<GymDay> get gymPlan => _gymPlan;
  List<TodoItem> get todos => _todos;
  List<WatchItem> get watchlist => _watchlist;

  GymDay get todayGymDay {
    final weekday = DateTime.now().weekday;
    return _gymPlan.firstWhere(
      (g) => g.weekday == weekday,
      orElse: () => GymDay(weekday: weekday, dayName: 'Today'),
    );
  }

  void loadAll() {
    _academics = StorageService.loadAcademics()
      ..sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));
    _practice = StorageService.loadPractice()
      ..sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
    _hobbies = StorageService.loadHobbies();
    _gymPlan = StorageService.loadGymPlan();
    _todos = StorageService.loadTodos();
    _watchlist = StorageService.loadWatchlist();
    notifyListeners();
  }

  /// Finds the soonest active reminder across every section for the Home Dashboard
  NextReminderSummary? get nextUpcomingReminder {
    final now = DateTime.now();
    NextReminderSummary? soonest;

    void consider(DateTime dt, String title, String category) {
      if (dt.isAfter(now)) {
        if (soonest == null || dt.isBefore(soonest!.dateTime)) {
          soonest = NextReminderSummary(
            title: title,
            category: category,
            dateTime: dt,
          );
        }
      }
    }

    for (final a in _academics.where((e) => !e.isDone)) {
      for (final r in a.reminders.where((e) => e.isEnabled)) {
        consider(r.dateTime, '${a.subject} (${r.label})',
            a.type == AcademicType.quiz ? 'Quiz' : 'Assignment');
      }
    }

    for (final p in _practice.where((e) => !e.isDone)) {
      for (final r in p.reminders.where((e) => e.isEnabled)) {
        consider(r.dateTime, '${p.subject}: ${p.topic}', 'Practice');
      }
    }

    for (final h in _hobbies) {
      for (final r in h.reminders.where((e) => e.isEnabled)) {
        consider(r.dateTime, h.name, 'Hobby');
      }
    }

    for (final g in _gymPlan) {
      if (!g.isRestDay) {
        int daysUntil = (g.weekday - now.weekday + 7) % 7;
        DateTime workoutDt = DateTime(
                now.year, now.month, now.day, g.gymHour, g.gymMinute)
            .add(Duration(days: daysUntil));
        if (workoutDt.isBefore(now)) {
          workoutDt = workoutDt.add(const Duration(days: 7));
        }
        final twoHrsBefore = workoutDt.subtract(const Duration(hours: 2));
        final effectiveDt = twoHrsBefore.isAfter(now)
            ? twoHrsBefore
            : twoHrsBefore.add(const Duration(days: 7));
        consider(effectiveDt, '${g.workoutName} (2h prep)', 'Gym');
      }
      for (final r in g.extraReminders.where((e) => e.isEnabled)) {
        consider(r.dateTime, '${g.workoutName} (${r.label})', 'Gym');
      }
    }

    for (final t in _todos.where((e) => !e.isCompleted)) {
      for (final r in t.reminders.where((e) => e.isEnabled)) {
        consider(r.dateTime, t.title, 'To-Do');
      }
    }

    for (final w in _watchlist) {
      for (final r in w.reminders.where((e) => e.isEnabled)) {
        consider(r.dateTime, w.title, 'Watchlist');
      }
    }

    return soonest;
  }

  // --- Academics CRUD ---
  Future<void> addOrUpdateAcademic(AcademicItem item) async {
    await StorageService.saveAcademic(item);
    if (item.isDone) {
      await AlarmService.cancelMultipleReminders(item.reminders);
    } else {
      await AlarmService.scheduleMultipleReminders(
        reminders: item.reminders,
        title: '${item.type.name.toUpperCase()}: ${item.subject}',
        subtitle: item.topics,
      );
    }
    loadAll();
  }

  Future<void> toggleAcademicDone(AcademicItem item) async {
    final updated = item.copyWith(isDone: !item.isDone);
    await addOrUpdateAcademic(updated);
  }

  Future<void> deleteAcademic(AcademicItem item) async {
    await AlarmService.cancelMultipleReminders(item.reminders);
    await StorageService.deleteAcademic(item.id);
    loadAll();
  }

  // --- Practice CRUD ---
  Future<void> addOrUpdatePractice(PracticeItem item) async {
    await StorageService.savePractice(item);
    if (item.isDone) {
      await AlarmService.cancelMultipleReminders(item.reminders);
    } else {
      await AlarmService.scheduleMultipleReminders(
        reminders: item.reminders,
        title: 'Practice: ${item.subject}',
        subtitle: '${item.topic} — ${item.whatToPractice}',
      );
    }
    loadAll();
  }

  Future<void> togglePracticeDone(PracticeItem item) async {
    if (!item.isDone && item.repeat != RepeatFrequency.none) {
      // Advance scheduled date & active reminders by 1 day or 7 days for repeating tasks
      final delta = item.repeat == RepeatFrequency.daily
          ? const Duration(days: 1)
          : const Duration(days: 7);
      final shiftedReminders = item.reminders
          .map((r) => r.copyWith(dateTime: r.dateTime.add(delta)))
          .toList();
      final nextCycle = item.copyWith(
        scheduledDateTime: item.scheduledDateTime.add(delta),
        reminders: shiftedReminders,
        isDone: false,
      );
      await addOrUpdatePractice(nextCycle);
    } else {
      await addOrUpdatePractice(item.copyWith(isDone: !item.isDone));
    }
  }

  Future<void> deletePractice(PracticeItem item) async {
    await AlarmService.cancelMultipleReminders(item.reminders);
    await StorageService.deletePractice(item.id);
    loadAll();
  }

  // --- Hobbies CRUD ---
  Future<void> addOrUpdateHobby(HobbyItem item) async {
    await StorageService.saveHobby(item);
    await AlarmService.scheduleMultipleReminders(
      reminders: item.reminders,
      title: 'Hobby Time: ${item.name}',
      subtitle: item.notes.isEmpty ? 'Time to enjoy your hobby!' : item.notes,
    );
    loadAll();
  }

  Future<void> logHobbySession(HobbyItem hobby, HobbySession session) async {
    final updated = hobby.copyWith(
      sessions: [...hobby.sessions, session],
    );
    await StorageService.saveHobby(updated);
    loadAll();
  }

  Future<void> deleteHobby(HobbyItem item) async {
    await AlarmService.cancelMultipleReminders(item.reminders);
    await StorageService.deleteHobby(item.id);
    loadAll();
  }

  // --- Gym CRUD ---
  Future<void> updateGymDay(GymDay day) async {
    await StorageService.saveGymDay(day);
    await AlarmService.syncGymDayAlarms(day);
    loadAll();
  }

  // --- To-Do CRUD ---
  Future<void> addOrUpdateTodo(TodoItem item) async {
    await StorageService.saveTodo(item);
    if (item.isCompleted) {
      await AlarmService.cancelMultipleReminders(item.reminders);
    } else {
      await AlarmService.scheduleMultipleReminders(
        reminders: item.reminders,
        title: 'To-Do: ${item.title}',
        subtitle: 'Priority: ${item.priority.name.toUpperCase()}',
      );
    }
    loadAll();
  }

  Future<void> toggleTodoCompleted(TodoItem item) async {
    await addOrUpdateTodo(item.copyWith(isCompleted: !item.isCompleted));
  }

  Future<void> deleteTodo(TodoItem item) async {
    await AlarmService.cancelMultipleReminders(item.reminders);
    await StorageService.deleteTodo(item.id);
    loadAll();
  }

  // --- Watchlist CRUD ---
  Future<void> addOrUpdateWatchItem(WatchItem item) async {
    await StorageService.saveWatchItem(item);
    await AlarmService.scheduleMultipleReminders(
      reminders: item.reminders,
      title: 'Watchlist: ${item.title}',
      subtitle: item.mediaType.name.toUpperCase(),
    );
    loadAll();
  }

  Future<void> deleteWatchItem(WatchItem item) async {
    await AlarmService.cancelMultipleReminders(item.reminders);
    await StorageService.deleteWatchItem(item.id);
    loadAll();
  }
}
