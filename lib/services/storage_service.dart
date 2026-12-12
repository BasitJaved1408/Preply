import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/academic_item.dart';
import '../models/chat_message.dart';
import '../models/gym_day.dart';
import '../models/hobby_item.dart';
import '../models/practice_item.dart';
import '../models/todo_item.dart';
import '../models/watch_item.dart';

class StorageService {
  static const String settingsBoxName = 'settings_box';
  static const String academicsBoxName = 'academics_box';
  static const String practiceBoxName = 'practice_box';
  static const String hobbiesBoxName = 'hobbies_box';
  static const String gymBoxName = 'gym_box';
  static const String todosBoxName = 'todos_box';
  static const String watchlistBoxName = 'watchlist_box';
  static const String chatBoxName = 'chat_box';

  static const _secureStorage = FlutterSecureStorage();
  static const _apiKeyStorageKey = 'gemini_api_key';
static const String _cleoColorKey = 'cleo_body_color';
static const String _cleoColorKey = 'cleo_body_color';

  static int get cleoBodyColorValue =>
      Hive.box(settingsBoxName).get(_cleoColorKey, defaultValue: 0xFFFFFFFF)
          as int;

  static Future<void> setCleoBodyColor(int colorValue) async {
    await Hive.box(settingsBoxName).put(_cleoColorKey, colorValue);
  }  
  /// Initialize Hive and open all local boxes
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(settingsBoxName),
      Hive.openBox(academicsBoxName),
      Hive.openBox(practiceBoxName),
      Hive.openBox(hobbiesBoxName),
      Hive.openBox(gymBoxName),
      Hive.openBox(todosBoxName),
      Hive.openBox(watchlistBoxName),
      Hive.openBox(chatBoxName),
    ]);
  }

  // --- Settings ---
  static Box get _settings => Hive.box(settingsBoxName);

  static bool get hasCompletedOnboarding =>
      (_settings.get('onboarding_done') as bool?) ?? false;

  static Future<void> setOnboardingCompleted(bool value) =>
      _settings.put('onboarding_done', value);

  static String get themeMode =>
      (_settings.get('theme_mode') as String?) ?? 'system';

  static Future<void> setThemeMode(String mode) =>
      _settings.put('theme_mode', mode);

  static String get selectedRingtone =>
      (_settings.get('ringtone') as String?) ??
      'assets/sounds/alarm_classic.mp3';

  static Future<void> setSelectedRingtone(String assetPath) =>
      _settings.put('ringtone', assetPath);

  static int get snoozeMinutes =>
      (_settings.get('snooze_minutes') as int?) ?? 10;

  static Future<void> setSnoozeMinutes(int minutes) =>
      _settings.put('snooze_minutes', minutes);

  // --- Secure Gemini API Key ---
  static Future<String?> getGeminiApiKey() =>
      _secureStorage.read(key: _apiKeyStorageKey);

  static Future<void> saveGeminiApiKey(String key) =>
      _secureStorage.write(key: _apiKeyStorageKey, value: key.trim());

  // --- Academics (Quizzes & Assignments) ---
  static List<AcademicItem> loadAcademics() {
    final box = Hive.box(academicsBoxName);
    return box.values
        .map((e) => AcademicItem.fromMap(e as Map<dynamic, dynamic>))
        .toList();
  }

  static Future<void> saveAcademic(AcademicItem item) =>
      Hive.box(academicsBoxName).put(item.id, item.toMap());

  static Future<void> deleteAcademic(String id) =>
      Hive.box(academicsBoxName).delete(id);

  // --- Practice ---
  static List<PracticeItem> loadPractice() {
    final box = Hive.box(practiceBoxName);
    return box.values
        .map((e) => PracticeItem.fromMap(e as Map<dynamic, dynamic>))
        .toList();
  }

  static Future<void> savePractice(PracticeItem item) =>
      Hive.box(practiceBoxName).put(item.id, item.toMap());

  static Future<void> deletePractice(String id) =>
      Hive.box(practiceBoxName).delete(id);

  // --- Hobbies ---
  static List<HobbyItem> loadHobbies() {
    final box = Hive.box(hobbiesBoxName);
    return box.values
        .map((e) => HobbyItem.fromMap(e as Map<dynamic, dynamic>))
        .toList();
  }

  static Future<void> saveHobby(HobbyItem item) =>
      Hive.box(hobbiesBoxName).put(item.id, item.toMap());

  static Future<void> deleteHobby(String id) =>
      Hive.box(hobbiesBoxName).delete(id);

  // --- Gym Plan (7 Days: Mon=1 .. Sun=7) ---
  static List<GymDay> loadGymPlan() {
    final box = Hive.box(gymBoxName);
    if (box.isEmpty) {
      const days = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      return List.generate(
        7,
        (i) => GymDay(
          weekday: i + 1,
          dayName: days[i],
          isRestDay: i == 6, // Sunday default rest day
          workoutName: i == 6 ? 'Rest & Recovery' : 'Workout Day',
        ),
      );
    }
    final list = box.values
        .map((e) => GymDay.fromMap(e as Map<dynamic, dynamic>))
        .toList();
    list.sort((a, b) => a.weekday.compareTo(b.weekday));
    return list;
  }

  static Future<void> saveGymDay(GymDay day) =>
      Hive.box(gymBoxName).put(day.weekday, day.toMap());

  // --- To-Do List ---
  static List<TodoItem> loadTodos() {
    final box = Hive.box(todosBoxName);
    return box.values
        .map((e) => TodoItem.fromMap(e as Map<dynamic, dynamic>))
        .toList();
  }

  static Future<void> saveTodo(TodoItem item) =>
      Hive.box(todosBoxName).put(item.id, item.toMap());

  static Future<void> deleteTodo(String id) =>
      Hive.box(todosBoxName).delete(id);

  // --- Watchlist ---
  static List<WatchItem> loadWatchlist() {
    final box = Hive.box(watchlistBoxName);
    return box.values
        .map((e) => WatchItem.fromMap(e as Map<dynamic, dynamic>))
        .toList();
  }

  static Future<void> saveWatchItem(WatchItem item) =>
      Hive.box(watchlistBoxName).put(item.id, item.toMap());

  static Future<void> deleteWatchItem(String id) =>
      Hive.box(watchlistBoxName).delete(id);

  // --- Peachy Chat History ---
  static List<ChatMessage> loadChatHistory() {
    final box = Hive.box(chatBoxName);
    final messages = box.values
        .map((e) => ChatMessage.fromMap(e as Map<dynamic, dynamic>))
        .toList();
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  static Future<void> saveChatMessage(ChatMessage msg) =>
      Hive.box(chatBoxName).put(msg.id, msg.toMap());

  static Future<void> clearChatHistory() => Hive.box(chatBoxName).clear();
}
