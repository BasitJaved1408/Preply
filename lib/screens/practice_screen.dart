import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/practice_item.dart';
import '../models/reminder_item.dart';
import '../providers/planner_provider.dart';
import '../widgets/multi_reminder_picker.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  void _openEditor(BuildContext context, {PracticeItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PracticeEditorSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final items = planner.practice;

    return Scaffold(
      body: items.isEmpty
          ? const Center(
              child: Text('No practice tasks yet.\nTap + to schedule practice!'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Checkbox(
                      value: item.isDone,
                      onChanged: (_) => planner.togglePracticeDone(item),
                    ),
                    title: Text(
                      '${item.subject} — ${item.topic}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        decoration:
                            item.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(item.whatToPractice),
                        const SizedBox(height: 4),
                        Text(
                          '${DateFormat('EEE, MMM d • hh:mm a').format(item.scheduledDateTime)}'
                          ' • Repeat: ${item.repeat.name.toUpperCase()}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        if (item.reminders.isNotEmpty)
                          Text(
                            '⏰ ${item.reminders.length} alarm(s) active',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (val) {
                        if (val == 'edit') {
                          _openEditor(context, existing: item);
                        } else if (val == 'delete') {
                          planner.deletePractice(item);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Practice'),
      ),
    );
  }
}

class _PracticeEditorSheet extends StatefulWidget {
  final PracticeItem? existing;

  const _PracticeEditorSheet({this.existing});

  @override
  State<_PracticeEditorSheet> createState() => _PracticeEditorSheetState();
}

class _PracticeEditorSheetState extends State<_PracticeEditorSheet> {
  late TextEditingController _subjectCtrl;
  late TextEditingController _topicCtrl;
  late TextEditingController _whatCtrl;
  late DateTime _scheduledDateTime;
  late RepeatFrequency _repeat;
  late List<ReminderItem> _reminders;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _subjectCtrl = TextEditingController(text: e?.subject ?? '');
    _topicCtrl = TextEditingController(text: e?.topic ?? '');
    _whatCtrl = TextEditingController(text: e?.whatToPractice ?? '');
    _scheduledDateTime =
        e?.scheduledDateTime ?? DateTime.now().add(const Duration(hours: 2));
    _repeat = e?.repeat ?? RepeatFrequency.none;
    _reminders = List<ReminderItem>.from(e?.reminders ?? []);
  }

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _scheduledDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledDateTime),
    );
    if (t == null) return;
    setState(() {
      _scheduledDateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _save() async {
    if (_subjectCtrl.text.trim().isEmpty) return;

    // Auto-add an "At time" alarm if the user didn't manually add any
    final effectiveReminders = _reminders.isEmpty &&
            _scheduledDateTime.isAfter(DateTime.now())
        ? [ReminderItem(dateTime: _scheduledDateTime, label: 'Practice Time')]
        : _reminders;

    final item = PracticeItem(
      id: widget.existing?.id,
      subject: _subjectCtrl.text.trim(),
      topic: _topicCtrl.text.trim(),
      whatToPractice: _whatCtrl.text.trim(),
      scheduledDateTime: _scheduledDateTime,
      repeat: _repeat,
      isDone: widget.existing?.isDone ?? false,
      reminders: effectiveReminders,
    );
    await context.read<PlannerProvider>().addOrUpdatePractice(item);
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
              widget.existing == null ? 'New Practice Task' : 'Edit Practice',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _topicCtrl,
              decoration: const InputDecoration(labelText: 'Topic'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _whatCtrl,
              decoration: const InputDecoration(labelText: 'What to practice'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: const Text('Practice Date & Time'),
              subtitle: Text(DateFormat('EEE, MMM d, yyyy • hh:mm a')
                  .format(_scheduledDateTime)),
              trailing: TextButton(
                onPressed: _pickDateTime,
                child: const Text('Change'),
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<RepeatFrequency>(
              segments: const [
                ButtonSegment(value: RepeatFrequency.none, label: Text('Once')),
                ButtonSegment(
                    value: RepeatFrequency.daily, label: Text('Daily')),
                ButtonSegment(
                    value: RepeatFrequency.weekly, label: Text('Weekly')),
              ],
              selected: {_repeat},
              onSelectionChanged: (s) => setState(() => _repeat = s.first),
            ),
            const Divider(height: 24),
            MultiReminderPicker(
              reminders: _reminders,
              referenceDateTime: _scheduledDateTime,
              onChanged: (list) => setState(() => _reminders = list),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Practice & Alarms'),
            ),
          ],
        ),
      ),
    );
  }
}
