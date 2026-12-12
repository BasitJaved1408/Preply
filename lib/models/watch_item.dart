import 'package:uuid/uuid.dart';
import 'reminder_item.dart';

enum WatchMediaType { movie, series }

enum WatchStatus { toWatch, watching, watched }

class WatchItem {
  final String id;
  final String title;
  final WatchMediaType mediaType;
  final WatchStatus status;
  final double rating; // 0.0 to 5.0
  final String notes;
  final List<ReminderItem> reminders;

  WatchItem({
    String? id,
    required this.title,
    this.mediaType = WatchMediaType.movie,
    this.status = WatchStatus.toWatch,
    this.rating = 0.0,
    this.notes = '',
    List<ReminderItem>? reminders,
  })  : id = id ?? const Uuid().v4(),
        reminders = reminders ?? [];

  WatchItem copyWith({
    String? id,
    String? title,
    WatchMediaType? mediaType,
    WatchStatus? status,
    double? rating,
    String? notes,
    List<ReminderItem>? reminders,
  }) {
    return WatchItem(
      id: id ?? this.id,
      title: title ?? this.title,
      mediaType: mediaType ?? this.mediaType,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      reminders: reminders ?? this.reminders,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'mediaType': mediaType.name,
      'status': status.name,
      'rating': rating,
      'notes': notes,
      'reminders': reminders.map((r) => r.toMap()).toList(),
    };
  }

  factory WatchItem.fromMap(Map<dynamic, dynamic> map) {
    return WatchItem(
      id: map['id'] as String,
      title: map['title'] as String,
      mediaType: WatchMediaType.values.firstWhere(
        (e) => e.name == map['mediaType'],
        orElse: () => WatchMediaType.movie,
      ),
      status: WatchStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => WatchStatus.toWatch,
      ),
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      notes: (map['notes'] as String?) ?? '',
      reminders: (map['reminders'] as List<dynamic>? ?? [])
          .map((e) => ReminderItem.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
