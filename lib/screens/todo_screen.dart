import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/reminder_item.dart';
import '../models/todo_item.dart';
import '../providers/planner_provider.dart';
import '../widgets/multi_reminder_picker.dart';

enum TodoFilter { all, today, pending, completed }

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  TodoFilter _filter = TodoFilter.all;

  void _openEditor(BuildContext context, {TodoItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TodoEditorSheet(existing: existing),
    );
  }

  List<TodoItem> _applyFilter(List<TodoItem> all) {
    final now = DateTime.now();
    return all.where((t) {
      switch (_filter) {
        case TodoFilter.all:
          return true;
        case TodoFilter.today:
          return t.dueDateTime != null &&
              t.dueDateTime!.year == now.year &&
              t.dueDateTime!.month == now.month &&
              t.dueDateTime!.day == now.day;
        case TodoFilter.pending:
          return !t.isCompleted;
        case TodoFilter.completed:
          return t.isCompleted;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final items = _applyFilter(planner.todos);

    return Scaffold(
      appBar: AppBar(title: const Text('To-Do List')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: TodoFilter.values.map((f) {
                final label = switch (f) {
                  TodoFilter.all => 'All',
                  TodoFilter.today => 'Today',
                  TodoFilter.pending => 'Pending',
                  TodoFilter.completed => 'Completed',
                };
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No tasks in this view.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final todo = items[index];
                      final priorityColor = switch (todo.priority) {
                        TodoPriority.high => Colors.red,
                        TodoPriority.medium => Colors.orange,
                        TodoPriority.low => Colors.green,
                      };

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Checkbox(
                            value: todo.isCompleted,
                            onChanged: (_) => planner.toggleTodoCompleted(todo),
                          ),
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: todo.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: priorityColor.withOpacity(0.16),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      todo.priority.name.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: priorityColor,
                                      ),
                                    ),
                                  ),
                                  if (todo.dueDateTime != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      DateFormat('MMM d, hh:mm a')
                                          .format(todo.dueDateTime!),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ],
                              ),
                              if (todo.reminders.isNotEmpty)
                                Text(
                                  '⏰ ${todo.reminders.length} alarm(s)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (val) {
                              if (val == 'edit') {
                                _openEditor(context, existing: todo);
                              } else if (val == 'delete') {
                                planner.deleteTodo(todo);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                  value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('New To-Do'),
      ),
    );
  }
}

class _TodoEditorSheet extends StatefulWidget {
  final TodoItem? existing;

  const _TodoEditorSheet({this.existing});

  @override
  State<_TodoEditorSheet> createState() => _TodoEditorSheetState();
}

class _TodoEditorSheetState extends State<_TodoEditorSheet> {
  late TextEditingController _titleCtrl;
  DateTime? _dueDateTime;
  late TodoPriority _priority;
  late List<ReminderItem> _reminders;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _dueDateTime = e?.dueDateTime;
    _priority = e?.priority ?? TodoPriority.medium;
    _reminders = List<ReminderItem>.from(e?.reminders ?? []);
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dueDateTime ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDateTime ?? now),
    );
    if (t == null) return;
    setState(() {
      _dueDateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    final item = TodoItem(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      dueDateTime: _dueDateTime,
      priority: _priority,
      isCompleted: widget.existing?.isCompleted ?? false,
      reminders: _reminders,
    );
    await context.read<PlannerProvider>().addOrUpdateTodo(item);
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
              widget.existing == null ? 'New To-Do' : 'Edit To-Do',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Task Title'),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TodoPriority>(
              segments: const [
                ButtonSegment(value: TodoPriority.low, label: Text('Low')),
                ButtonSegment(
                    value: TodoPriority.medium, label: Text('Medium')),
                ButtonSegment(value: TodoPriority.high, label: Text('High')),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Optional Due Date & Time'),
              subtitle: Text(_dueDateTime == null
                  ? 'None'
                  : DateFormat('EEE, MMM d • hh:mm a').format(_dueDateTime!)),
              trailing: TextButton(
                onPressed: _pickDue,
                child: const Text('Set'),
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
              child: const Text('Save To-Do'),
            ),
          ],
        ),
      ),
    );
  }
}
