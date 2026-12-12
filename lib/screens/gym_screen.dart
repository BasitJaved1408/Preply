import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gym_day.dart';
import '../models/reminder_item.dart';
import '../providers/planner_provider.dart';
import '../widgets/multi_reminder_picker.dart';

class GymScreen extends StatelessWidget {
  final bool embedded;

  const GymScreen({super.key, this.embedded = false});

  void _editDay(BuildContext context, GymDay day) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _GymDayEditorSheet(day: day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final days = planner.gymPlan;

    final body = ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final isToday = day.weekday == DateTime.now().weekday;
        final timeStr =
            '${day.gymHour.toString().padLeft(2, '0')}:${day.gymMinute.toString().padLeft(2, '0')}';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: isToday
                  ? Theme.of(context).colorScheme.primary
                  : Colors.orange.withOpacity(0.2),
              width: isToday ? 2 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      day.dayName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'TODAY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editDay(context, day),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (day.isRestDay)
                  const Text(
                    'Rest & Recovery Day (No gym alarm)',
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.w700),
                  )
                else ...[
                  Text(
                    '${day.workoutName} • Gym at $timeStr',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '⏰ Auto-alarm rings 2 hours before every week',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (day.exercises.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...day.exercises.map(
                      (ex) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('• ${ex.name}'),
                            Text(
                              ex.setsReps,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );

    if (embedded) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Gym Plan')),
      body: body,
    );
  }
}

class _GymDayEditorSheet extends StatefulWidget {
  final GymDay day;

  const _GymDayEditorSheet({required this.day});

  @override
  State<_GymDayEditorSheet> createState() => _GymDayEditorSheetState();
}

class _GymDayEditorSheetState extends State<_GymDayEditorSheet> {
  late bool _isRestDay;
  late TextEditingController _workoutCtrl;
  late TimeOfDay _gymTime;
  late List<GymExercise> _exercises;
  late List<ReminderItem> _extraReminders;

  final _exNameCtrl = TextEditingController();
  final _exSetsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isRestDay = widget.day.isRestDay;
    _workoutCtrl = TextEditingController(text: widget.day.workoutName);
    _gymTime = TimeOfDay(
      hour: widget.day.gymHour,
      minute: widget.day.gymMinute,
    );
    _exercises = List<GymExercise>.from(widget.day.exercises);
    _extraReminders = List<ReminderItem>.from(widget.day.extraReminders);
  }

  void _addExercise() {
    if (_exNameCtrl.text.trim().isEmpty) return;
    setState(() {
      _exercises.add(
        GymExercise(
          name: _exNameCtrl.text.trim(),
          setsReps: _exSetsCtrl.text.trim().isEmpty
              ? '3 x 12'
              : _exSetsCtrl.text.trim(),
        ),
      );
      _exNameCtrl.clear();
      _exSetsCtrl.clear();
    });
  }

  Future<void> _save() async {
    final updated = widget.day.copyWith(
      isRestDay: _isRestDay,
      workoutName: _workoutCtrl.text.trim().isEmpty
          ? 'Workout'
          : _workoutCtrl.text.trim(),
      gymHour: _gymTime.hour,
      gymMinute: _gymTime.minute,
      exercises: _exercises,
      extraReminders: _extraReminders,
    );
    await context.read<PlannerProvider>().updateGymDay(updated);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Edit ${widget.day.dayName}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Rest Day'),
              value: _isRestDay,
              onChanged: (v) => setState(() => _isRestDay = v),
            ),
            if (!_isRestDay) ...[
              TextField(
                controller: _workoutCtrl,
                decoration: const InputDecoration(
                    labelText: 'Workout Focus (e.g. Chest & Triceps)'),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                title: const Text('Gym Time (Alarm rings 2 hrs before)'),
                subtitle: Text(_gymTime.format(context)),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _gymTime,
                    );
                    if (picked != null) setState(() => _gymTime = picked);
                  },
                  child: const Text('Change'),
                ),
              ),
              const Divider(),
              const Text('Exercises',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _exNameCtrl,
                      decoration:
                          const InputDecoration(hintText: 'Exercise name'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _exSetsCtrl,
                      decoration: const InputDecoration(hintText: '4 x 10'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, size: 30),
                    onPressed: _addExercise,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._exercises.asMap().entries.map(
                    (entry) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(entry.value.name),
                      subtitle: Text(entry.value.setsReps),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            setState(() => _exercises.removeAt(entry.key)),
                      ),
                    ),
                  ),
              const Divider(),
              MultiReminderPicker(
                reminders: _extraReminders,
                onChanged: (list) => setState(() => _extraReminders = list),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Gym Plan'),
            ),
          ],
        ),
      ),
    );
  }
}
