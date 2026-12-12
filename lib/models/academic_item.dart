import 'package:uuid/uuid.dart';
import 'reminder_item.dart';

enum AcademicType { quiz, assignment }

class AcademicItem {
  final String id;
  final AcademicType type;
  final String subject;
  final String topics;
  final DateTime dueDateTime;
  final bool isDone;
  final List<ReminderItem> reminders;

  AcademicItem({
    String? id,
    required this.type,
    required this.subject,
    required this.topics,
    required this.dueDateTime,
    this.isDone = false,
    List<ReminderItem>? reminders,
  })  : id = id ?? const Uuid().v4(),
        reminders = reminders ?? [];

  bool get isOverdue => !isDone && dueDateTime.isBefore(DateTime.now());

  AcademicItem copyWith({
    String? id,
    AcademicType? type,
    String? subject,
    String? topics,
    DateTime? dueDateTime,
    bool? isDone,
    List<ReminderItem>? reminders,
  }) {
    return AcademicItem(
      id: id ?? this.id,
      type: type ?? this.type,
      subject: subject ?? this.subject,
      topics: topics ?? this.topics,
      dueDateTime: dueDateTime ?? this.dueDateTime,
      isDone: isDone ?? this.isDone,
      reminders: reminders ?? this.reminders,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'subject': subject,
      'topics': topics,
      'dueDateTime': dueDateTime.toIso8601String(),
      'isDone': isDone,
      'reminders': reminders.map((r) => r.toMap()).toList(),
    };
  }

  factory AcademicItem.fromMap(Map<dynamic, dynamic> map) {
    return AcademicItem(
      id: map['id'] as String,
      type: AcademicType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AcademicType.quiz,
      ),
      subject: map['subject'] as String,
      topics: map['topics'] as String,
      dueDateTime: DateTime.parse(map['dueDateTime'] as String),
      isDone: (map['isDone'] as bool?) ?? false,
      reminders: (map['reminders'] as List<dynamic>? ?? [])
          .map((e) => ReminderItem.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
