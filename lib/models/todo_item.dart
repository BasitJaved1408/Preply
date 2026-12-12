import 'package:uuid/uuid.dart';
import 'reminder_item.dart';

enum TodoPriority { low, medium, high }

class TodoItem {
  final String id;
  final String title;
  final DateTime? dueDateTime;
  final TodoPriority priority;
  final bool isCompleted;
  final List<ReminderItem> reminders;

  TodoItem({
    String? id,
    required this.title,
    this.dueDateTime,
    this.priority = TodoPriority.medium,
    this.isCompleted = false,
    List<ReminderItem>? reminders,
  })  : id = id ?? const Uuid().v4(),
        reminders = reminders ?? [];

  TodoItem copyWith({
    String? id,
    String? title,
    DateTime? dueDateTime,
    bool clearDueDate = false,
    TodoPriority? priority,
    bool? isCompleted,
    List<ReminderItem>? reminders,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDateTime: clearDueDate ? null : (dueDateTime ?? this.dueDateTime),
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      reminders: reminders ?? this.reminders,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dueDateTime': dueDateTime?.toIso8601String(),
      'priority': priority.name,
      'isCompleted': isCompleted,
      'reminders': reminders.map((r) => r.toMap()).toList(),
    };
  }

  factory TodoItem.fromMap(Map<dynamic, dynamic> map) {
    return TodoItem(
      id: map['id'] as String,
      title: map['title'] as String,
      dueDateTime: map['dueDateTime'] != null
          ? DateTime.parse(map['dueDateTime'] as String)
          : null,
      priority: TodoPriority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => TodoPriority.medium,
      ),
      isCompleted: (map['isCompleted'] as bool?) ?? false,
      reminders: (map['reminders'] as List<dynamic>? ?? [])
          .map((e) => ReminderItem.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
