import 'package:uuid/uuid.dart';
import 'reminder_item.dart';

enum RepeatFrequency { none, daily, weekly }

class PracticeItem {
  final String id;
  final String subject;
  final String topic;
  final String whatToPractice;
  final DateTime scheduledDateTime;
  final RepeatFrequency repeat;
  final bool isDone;
  final List<ReminderItem> reminders;

  PracticeItem({
    String? id,
    required this.subject,
    required this.topic,
    required this.whatToPractice,
    required this.scheduledDateTime,
    this.repeat = RepeatFrequency.none,
    this.isDone = false,
    List<ReminderItem>? reminders,
  })  : id = id ?? const Uuid().v4(),
        reminders = reminders ?? [];

  PracticeItem copyWith({
    String? id,
    String? subject,
    String? topic,
    String? whatToPractice,
    DateTime? scheduledDateTime,
    RepeatFrequency? repeat,
    bool? isDone,
    List<ReminderItem>? reminders,
  }) {
    return PracticeItem(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      whatToPractice: whatToPractice ?? this.whatToPractice,
      scheduledDateTime: scheduledDateTime ?? this.scheduledDateTime,
      repeat: repeat ?? this.repeat,
      isDone: isDone ?? this.isDone,
      reminders: reminders ?? this.reminders,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'topic': topic,
      'whatToPractice': whatToPractice,
      'scheduledDateTime': scheduledDateTime.toIso8601String(),
      'repeat': repeat.name,
      'isDone': isDone,
      'reminders': reminders.map((r) => r.toMap()).toList(),
    };
  }

  factory PracticeItem.fromMap(Map<dynamic, dynamic> map) {
    return PracticeItem(
      id: map['id'] as String,
      subject: map['subject'] as String,
      topic: map['topic'] as String,
      whatToPractice: map['whatToPractice'] as String,
      scheduledDateTime: DateTime.parse(map['scheduledDateTime'] as String),
      repeat: RepeatFrequency.values.firstWhere(
        (e) => e.name == map['repeat'],
        orElse: () => RepeatFrequency.none,
      ),
      isDone: (map['isDone'] as bool?) ?? false,
      reminders: (map['reminders'] as List<dynamic>? ?? [])
          .map((e) => ReminderItem.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
