import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import 'storage_service.dart';

class GeminiService {
  /// Builds a live context snapshot of all user data in Preply
  static String _buildPlannerContext() {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, MMM d, yyyy • hh:mm a').format(now);

    final academics = StorageService.loadAcademics()
        .where((a) => !a.isDone)
        .toList()
      ..sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));

    final practice = StorageService.loadPractice()
        .where((p) => !p.isDone)
        .toList();

    final gymPlan = StorageService.loadGymPlan();
    final todayGym = gymPlan.firstWhere((g) => g.weekday == now.weekday);

    final todos = StorageService.loadTodos()
        .where((t) => !t.isCompleted)
        .toList();

    final hobbies = StorageService.loadHobbies();
    final watchlist = StorageService.loadWatchlist();

    final buffer = StringBuffer();
    buffer.writeln('Current Date & Time: $dateStr');
    buffer.writeln('\n--- UPCOMING QUIZZES & ASSIGNMENTS ---');
    if (academics.isEmpty) {
      buffer.writeln('None pending.');
    } else {
      for (final a in academics.take(10)) {
        final due = DateFormat('MMM d, hh:mm a').format(a.dueDateTime);
        buffer.writeln(
            '- [${a.type.name.toUpperCase()}] ${a.subject}: ${a.topics} (Due: $due${a.isOverdue ? " - OVERDUE" : ""})');
      }
    }

    buffer.writeln('\n--- PRACTICE TASKS ---');
    if (practice.isEmpty) {
      buffer.writeln('None pending.');
    } else {
      for (final p in practice.take(8)) {
        buffer.writeln(
            '- ${p.subject} (${p.topic}): ${p.whatToPractice} [Repeat: ${p.repeat.name}]');
      }
    }

    buffer.writeln('\n--- TODAY\'S GYM PLAN (${todayGym.dayName}) ---');
    if (todayGym.isRestDay) {
      buffer.writeln('Rest Day!');
    } else {
      final exList = todayGym.exercises
          .map((e) => '${e.name} (${e.setsReps})')
          .join(', ');
      buffer.writeln(
          'Workout: ${todayGym.workoutName} at ${todayGym.gymHour.toString().padLeft(2, '0')}:${todayGym.gymMinute.toString().padLeft(2, '0')}. Exercises: ${exList.isEmpty ? "Not listed yet" : exList}');
    }

    buffer.writeln('\n--- PENDING TO-DO LIST ---');
    if (todos.isEmpty) {
      buffer.writeln('All caught up!');
    } else {
      for (final t in todos.take(10)) {
        buffer.writeln('- [${t.priority.name.toUpperCase()}] ${t.title}');
      }
    }

    buffer.writeln('\n--- HOBBIES ---');
    buffer.writeln(hobbies.isEmpty
        ? 'No hobbies added.'
        : hobbies.map((h) => '${h.name} (${h.totalMinutes} mins logged)').join(', '));

    buffer.writeln('\n--- WATCHLIST ---');
    buffer.writeln(watchlist.isEmpty
        ? 'Empty watchlist.'
        : watchlist
            .take(6)
            .map((w) => '${w.title} (${w.status.name})')
            .join(', '));

    return buffer.toString();
  }

  static Future<String> askPeachy(String userMessage) async {
    final apiKey = await StorageService.getGeminiApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return 'Oops! 🍊 Please paste your Gemini API key in Settings first so I can wake up and help you plan!';
    }

    try {
      final contextData = _buildPlannerContext();
      final systemPrompt = '''
You are Peachy, a cute, warm, encouraging, and playful orange mascot inside the Preply personal planner app.
You talk like a supportive best friend—upbeat, practical, concise, and never preachy.
Use occasional light fruit/sparkle emojis (🍊✨💪📚), keep advice actionable and easy to read with short bullet points when helpful, and always base your recommendations on the user's real schedule below:

$contextData
''';

      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        systemInstruction: Content.system(systemPrompt),
      );

      final response = await model.generateContent([Content.text(userMessage)]);
      return response.text ??
          'Hmm, my orange brain went blank for a second! Try asking me again? 🍊';
    } catch (e) {
      return 'I hit a little snag connecting to Gemini ($e). Double-check your API key in Settings and your internet connection! 🍊';
    }
  }
}
