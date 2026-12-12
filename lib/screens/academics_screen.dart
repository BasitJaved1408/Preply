import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/academic_item.dart';
import '../models/reminder_item.dart';
import '../providers/planner_provider.dart';
import '../widgets/multi_reminder_picker.dart';

class AcademicsScreen extends StatelessWidget {
  const AcademicsScreen({super.key});

  void _openEditor(BuildContext context, {AcademicItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AcademicEditorSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final items = planner.academics;

    return Scaffold(
      body: items.isEmpty
          ? const Center(
              child: Text('No quizzes or assignments yet.\nTap + to add one!'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final overdue = item.isOverdue;

                return Card(
                  color: overdue
                      ? Colors.red.withOpacity(0.08)
                      : null,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Checkbox(
                      value: item.isDone,
                      onChanged: (_) => planner.toggleAcademicDone(item),
                    ),
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.type == AcademicType.quiz
                                ? Colors.orange.withOpacity(0.18)
                                : Colors.blue.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.type.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.subject,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              decoration: item.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.topics),
                          const SizedBox(height: 4),
                          Text(
                            'Due: ${DateFormat('EEE, MMM d • hh:mm a').format(item.dueDateTime)}'
                            '${overdue ? " • OVERDUE" : ""}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: overdue ? Colors.red : Colors.grey,
                            ),
                          ),
                          if (item.reminders.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '⏰ ${item.reminders.length} alarm(s) set',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (val) {
                        if (val == 'edit') {
                          _openEditor(context, existing: item);
                        } else if (val == 'delete') {
                          planner.deleteAcademic(item);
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
        label: const Text('Add Quiz / Task'),
      ),
    );
  }
}

class _AcademicEditorSheet extends StatefulWidget {
  final AcademicItem? existing;

  const _AcademicEditorSheet({this.existing});

  @override
  State<_AcademicEditorSheet> createState() => _AcademicEditorSheetState();
}

class _AcademicEditorSheetState extends State<_AcademicEditorSheet> {
  late AcademicType _type;
  late TextEditingController _subjectCtrl;
  late TextEditingController _topicsCtrl;
  late DateTime _dueDateTime;
  late List<ReminderItem> _reminders;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? AcademicType.quiz;
    _subjectCtrl = TextEditingController(text: e?.subject ?? '');
    _topicsCtrl = TextEditingController(text: e?.topics ?? '');
    _dueDateTime = e?.dueDateTime ?? DateTime.now().add(const Duration(days: 1));
    _reminders = List<ReminderItem>.from(e?.reminders ?? []);
  }

  Future<void> _pickDueDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dueDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDateTime),
    );
    if (t == null) return;
    setState(() {
      _dueDateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _save() async {
    if (_subjectCtrl.text.trim().isEmpty) return;
    final item = AcademicItem(
      id: widget.existing?.id,
      type: _type,
      subject: _subjectCtrl.text.trim(),
      topics: _topicsCtrl.text.trim(),
      dueDateTime: _dueDateTime,
      isDone: widget.existing?.isDone ?? false,
      reminders: _reminders,
    );
    await context.read<PlannerProvider>().addOrUpdateAcademic(item);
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
              widget.existing == null ? 'New Quiz / Assignment' : 'Edit Item',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            SegmentedButton<AcademicType>(
              segments: const [
                ButtonSegment(value: AcademicType.quiz, label: Text('Quiz')),
                ButtonSegment(
                    value: AcademicType.assignment, label: Text('Assignment')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _topicsCtrl,
              decoration: const InputDecoration(labelText: 'Topic(s) / Details'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Due Date & Time'),
              subtitle: Text(
                  DateFormat('EEE, MMM d, yyyy • hh:mm a').format(_dueDateTime)),
              trailing: TextButton(
                onPressed: _pickDueDateTime,
                child: const Text('Change'),
              ),
            ),
            const Divider(),
            MultiReminderPicker(
              reminders: _reminders,
              referenceDateTime: _dueDateTime,
              onChanged: (list) => setState(() => _reminders = list),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: const Text('Save & Schedule Alarms'),
            ),
          ],
        ),
      ),
    );
  }
}
