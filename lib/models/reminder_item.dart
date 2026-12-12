import 'package:uuid/uuid.dart';

class ReminderItem {
  final String id;
  final int alarmId; // Unique 32-bit int required by the alarm package
  final DateTime dateTime;
  final String label; // e.g., "At time", "1 hour before", "1 day before", "Custom"
  final bool isEnabled;

  ReminderItem({
    String? id,
    int? alarmId,
    required this.dateTime,
    this.label = 'Reminder',
    this.isEnabled = true,
  })  : id = id ?? const Uuid().v4(),
        alarmId = alarmId ?? _generateAlarmId();

  static int _generateAlarmId() {
    // Generates a safe positive 31-bit integer ID for Android AlarmManager
    return DateTime.now().microsecondsSinceEpoch.remainder(2147483000).abs() + 1;
  }

  ReminderItem copyWith({
    String? id,
    int? alarmId,
    DateTime? dateTime,
    String? label,
    bool? isEnabled,
  }) {
    return ReminderItem(
      id: id ?? this.id,
      alarmId: alarmId ?? this.alarmId,
      dateTime: dateTime ?? this.dateTime,
      label: label ?? this.label,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alarmId': alarmId,
      'dateTime': dateTime.toIso8601String(),
      'label': label,
      'isEnabled': isEnabled,
    };
  }

  factory ReminderItem.fromMap(Map<dynamic, dynamic> map) {
    return ReminderItem(
      id: map['id'] as String,
      alarmId: map['alarmId'] as int,
      dateTime: DateTime.parse(map['dateTime'] as String),
      label: (map['label'] as String?) ?? 'Reminder',
      isEnabled: (map['isEnabled'] as bool?) ?? true,
    );
  }
}
