import 'reminder_item.dart';

class GymExercise {
  final String name;
  final String setsReps; // e.g., "4 x 10"

  GymExercise({
    required this.name,
    required this.setsReps,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'setsReps': setsReps,
      };

  factory GymExercise.fromMap(Map<dynamic, dynamic> map) {
    return GymExercise(
      name: map['name'] as String,
      setsReps: map['setsReps'] as String,
    );
  }
}

class GymDay {
  final int weekday; // 1 = Monday ... 7 = Sunday
  final String dayName;
  final bool isRestDay;
  final String workoutName;
  final int gymHour; // 24-hour format (e.g., 18 for 6:00 PM)
  final int gymMinute;
  final List<GymExercise> exercises;
  final List<ReminderItem> extraReminders;

  GymDay({
    required this.weekday,
    required this.dayName,
    this.isRestDay = false,
    this.workoutName = 'Workout',
    this.gymHour = 18,
    this.gymMinute = 0,
    List<GymExercise>? exercises,
    List<ReminderItem>? extraReminders,
  })  : exercises = exercises ?? [],
        extraReminders = extraReminders ?? [];

  /// Deterministic alarm ID for the automatic 2-hour-before weekly alarm
  int get autoTwoHourAlarmId => 900000 + weekday;

  GymDay copyWith({
    int? weekday,
    String? dayName,
    bool? isRestDay,
    String? workoutName,
    int? gymHour,
    int? gymMinute,
    List<GymExercise>? exercises,
    List<ReminderItem>? extraReminders,
  }) {
    return GymDay(
      weekday: weekday ?? this.weekday,
      dayName: dayName ?? this.dayName,
      isRestDay: isRestDay ?? this.isRestDay,
      workoutName: workoutName ?? this.workoutName,
      gymHour: gymHour ?? this.gymHour,
      gymMinute: gymMinute ?? this.gymMinute,
      exercises: exercises ?? this.exercises,
      extraReminders: extraReminders ?? this.extraReminders,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weekday': weekday,
      'dayName': dayName,
      'isRestDay': isRestDay,
      'workoutName': workoutName,
      'gymHour': gymHour,
      'gymMinute': gymMinute,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'extraReminders': extraReminders.map((r) => r.toMap()).toList(),
    };
  }

  factory GymDay.fromMap(Map<dynamic, dynamic> map) {
    return GymDay(
      weekday: map['weekday'] as int,
      dayName: map['dayName'] as String,
      isRestDay: (map['isRestDay'] as bool?) ?? false,
      workoutName: (map['workoutName'] as String?) ?? 'Workout',
      gymHour: (map['gymHour'] as int?) ?? 18,
      gymMinute: (map['gymMinute'] as int?) ?? 0,
      exercises: (map['exercises'] as List<dynamic>? ?? [])
          .map((e) => GymExercise.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
      extraReminders: (map['extraReminders'] as List<dynamic>? ?? [])
          .map((e) => ReminderItem.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
