import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/hobby_item.dart';
import '../models/reminder_item.dart';
import '../providers/planner_provider.dart';
import '../widgets/multi_reminder_picker.dart';

class HobbiesScreen extends StatelessWidget {
  const HobbiesScreen({super.key});

  void _openEditor(BuildContext context, {HobbyItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _HobbyEditorSheet(existing: existing),
    );
  }

  Future<void> _logSession(BuildContext context, HobbyItem hobby) async {
    final minsCtrl = TextEditingController(text: '30');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Log ${hobby.name} Session'),
        content: TextField(
          controller: minsCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Duration (minutes)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, int.tryParse(minsCtrl.text) ?? 30),
            child: const Text('Log'),
          ),
        ],
      ),
    );

    if (result != null && result > 0 && context.mounted) {
      await context.read<PlannerProvider>().logHobbySession(
            hobby,
            HobbySession(date: DateTime.now(), durationMinutes: result),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final hobbies = planner.hobbies;

    return Scaffold(
      body: hobbies.isEmpty
          ? const Center(
              child: Text('No hobbies added yet.\nTap + to add a hobby!'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: hobbies.length,
              itemBuilder: (context, index) {
                final hobby = hobbies[index];
                final lastSession =
                    hobby.sessions.isNotEmpty ? hobby.sessions.last : null;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                hobby.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _openEditor(context, existing: hobby),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => planner.deleteHobby(hobby),
                            ),
                          ],
                        ),
                        if (hobby.notes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(hobby.notes),
                          ),
                        Text(
                          'Sessions: ${hobby.sessions.length} • Total: ${hobby.totalMinutes} mins',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        if (lastSession != null)
                          Text(
                            'Last session: ${DateFormat('MMM d').format(lastSession.date)} (${lastSession.durationMinutes} min)',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _logSession(context, hobby),
                              icon: const Icon(Icons.timer_outlined, size: 18),
                              label: const Text('Log Session'),
                            ),
                            const SizedBox(width: 12),
                            if (hobby.reminders.isNotEmpty)
                              Text(
                                '⏰ ${hobby.reminders.length} alarm(s)',
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Hobby'),
      ),
    );
  }
}

class _HobbyEditorSheet extends StatefulWidget {
  final HobbyItem? existing;

  const _HobbyEditorSheet({this.existing});

  @override
  State<_HobbyEditorSheet> createState() => _HobbyEditorSheetState();
}

class _HobbyEditorSheetState extends State<_HobbyEditorSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _notesCtrl;
  late List<ReminderItem> _reminders;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _notesCtrl = TextEditingController(text: widget.existing?.notes ?? '');
    _reminders = List<ReminderItem>.from(widget.existing?.reminders ?? []);
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    final item = HobbyItem(
      id: widget.existing?.id,
      name: _nameCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      sessions: widget.existing?.sessions ?? [],
      reminders: _reminders,
    );
    await context.read<PlannerProvider>().addOrUpdateHobby(item);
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
              widget.existing == null ? 'New Hobby' : 'Edit Hobby',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Hobby Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes / Goals'),
            ),
            const Divider(height: 24),
            MultiReminderPicker(
              reminders: _reminders,
              onChanged: (list) => setState(() => _reminders = list),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Hobby'),
            ),
          ],
        ),
      ),
    );
  }
}
