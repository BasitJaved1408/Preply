import 'package:uuid/uuid.dart';
import 'reminder_item.dart';

class HobbySession {
  final String id;
  final DateTime date;
  final int durationMinutes;

  HobbySession({
    String? id,
    required this.date,
    required this.durationMinutes,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'durationMinutes': durationMinutes,
    };
  }

  factory HobbySession.fromMap(Map<dynamic, dynamic> map) {
    return HobbySession(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      durationMinutes: map['durationMinutes'] as int,
    );
  }
}

class HobbyItem {
  final String id;
  final String name;
  final String notes;
  final List<HobbySession> sessions;
  final List<ReminderItem> reminders;

  HobbyItem({
    String? id,
    required this.name,
    this.notes = '',
    List<HobbySession>? sessions,
    List<ReminderItem>? reminders,
  })  : id = id ?? const Uuid().v4(),
        sessions = sessions ?? [],
        reminders = reminders ?? [];

  int get totalMinutes =>
      sessions.fold(0, (sum, session) => sum + session.durationMinutes);

  HobbyItem copyWith({
    String? id,
    String? name,
    String? notes,
    List<HobbySession>? sessions,
    List<ReminderItem>? reminders,
  }) {
    return HobbyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      sessions: sessions ?? this.sessions,
      reminders: reminders ?? this.reminders,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'notes': notes,
      'sessions': sessions.map((s) => s.toMap()).toList(),
      'reminders': reminders.map((r) => r.toMap()).toList(),
    };
  }

  factory HobbyItem.fromMap(Map<dynamic, dynamic> map) {
    return HobbyItem(
      id: map['id'] as String,
      name: map['name'] as String,
      notes: (map['notes'] as String?) ?? '',
      sessions: (map['sessions'] as List<dynamic>? ?? [])
          .map((e) => HobbySession.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
      reminders: (map['reminders'] as List<dynamic>? ?? [])
          .map((e) => ReminderItem.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
