import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reminder_item.dart';

class MultiReminderPicker extends StatelessWidget {
  final List<ReminderItem> reminders;
  final DateTime? referenceDateTime;
  final ValueChanged<List<ReminderItem>> onChanged;

  const MultiReminderPicker({
    super.key,
    required this.reminders,
    this.referenceDateTime,
    required this.onChanged,
  });

  void _addPreset(BuildContext context, Duration offset, String label) {
    final base = referenceDateTime ?? DateTime.now().add(const Duration(hours: 1));
    final target = base.subtract(offset);

    if (target.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"$label" is in the past—pick a custom time!')),
      );
      return;
    }

    final updated = [
      ...reminders,
      ReminderItem(dateTime: target, label: label),
    ];
    onChanged(updated);
  }

  Future<void> _addCustomReminder(BuildContext context) async {
    final now = DateTime.now();
    final initial = referenceDateTime != null && referenceDateTime!.isAfter(now)
        ? referenceDateTime!
        : now.add(const Duration(minutes: 30));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (pickedTime == null) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final updated = [
      ...reminders,
      ReminderItem(dateTime: combined, label: 'Custom Alarm'),
    ];
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.alarm_add, color: theme.colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Alarms (${reminders.length})',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _addCustomReminder(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Alarm'),
            ),
          ],
        ),
        if (referenceDateTime != null) ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                label: const Text('At time'),
                onPressed: () => _addPreset(context, Duration.zero, 'At time'),
              ),
              ActionChip(
                label: const Text('1 hr before'),
                onPressed: () =>
                    _addPreset(context, const Duration(hours: 1), '1 hr before'),
              ),
              ActionChip(
                label: const Text('1 day before'),
                onPressed: () =>
                    _addPreset(context, const Duration(days: 1), '1 day before'),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (reminders.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'No alarms set yet. Add one or more alarms above.',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          )
        else
          ...reminders.asMap().entries.map((entry) {
            final idx = entry.key;
            final rem = entry.value;
            final formatted =
                DateFormat('EEE, MMM d • hh:mm a').format(rem.dateTime);

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.notifications_active,
                      size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatted,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          rem.label,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      final updated = [...reminders]..removeAt(idx);
                      onChanged(updated);
                    },
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
