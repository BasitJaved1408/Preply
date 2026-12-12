import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/reminder_item.dart';
import '../models/watch_item.dart';
import '../providers/planner_provider.dart';
import '../widgets/multi_reminder_picker.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  void _openEditor(BuildContext context, {WatchItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _WatchEditorSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final items = planner.watchlist;

    return Scaffold(
      body: items.isEmpty
          ? const Center(
              child: Text('Your watchlist is empty.\nTap + to add a movie or series!'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final statusLabel = switch (item.status) {
                  WatchStatus.toWatch => 'To Watch',
                  WatchStatus.watching => 'Watching',
                  WatchStatus.watched => 'Watched',
                };

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Icon(
                      item.mediaType == WatchMediaType.movie
                          ? Icons.movie_outlined
                          : Icons.tv_outlined,
                      color: Theme.of(context).colorScheme.primary,
                      size: 30,
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '$statusLabel • ${item.mediaType.name.toUpperCase()}'
                          '${item.rating > 0 ? " • ⭐ ${item.rating.toStringAsFixed(1)}/5" : ""}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (item.notes.isNotEmpty) Text(item.notes),
                        if (item.reminders.isNotEmpty)
                          Text(
                            '⏰ ${item.reminders.length} watch alarm(s)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (val) {
                        if (val == 'edit') {
                          _openEditor(context, existing: item);
                        } else if (val == 'delete') {
                          planner.deleteWatchItem(item);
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
        label: const Text('Add Title'),
      ),
    );
  }
}

class _WatchEditorSheet extends StatefulWidget {
  final WatchItem? existing;

  const _WatchEditorSheet({this.existing});

  @override
  State<_WatchEditorSheet> createState() => _WatchEditorSheetState();
}

class _WatchEditorSheetState extends State<_WatchEditorSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _notesCtrl;
  late WatchMediaType _mediaType;
  late WatchStatus _status;
  late double _rating;
  late List<ReminderItem> _reminders;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _mediaType = e?.mediaType ?? WatchMediaType.movie;
    _status = e?.status ?? WatchStatus.toWatch;
    _rating = e?.rating ?? 0.0;
    _reminders = List<ReminderItem>.from(e?.reminders ?? []);
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    final item = WatchItem(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      mediaType: _mediaType,
      status: _status,
      rating: _rating,
      notes: _notesCtrl.text.trim(),
      reminders: _reminders,
    );
    await context.read<PlannerProvider>().addOrUpdateWatchItem(item);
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
              widget.existing == null ? 'Add to Watchlist' : 'Edit Watchlist',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            SegmentedButton<WatchMediaType>(
              segments: const [
                ButtonSegment(
                    value: WatchMediaType.movie, label: Text('Movie')),
                ButtonSegment(
                    value: WatchMediaType.series, label: Text('Series')),
              ],
              selected: {_mediaType},
              onSelectionChanged: (s) => setState(() => _mediaType = s.first),
            ),
            const SizedBox(height: 12),
            SegmentedButton<WatchStatus>(
              segments: const [
                ButtonSegment(
                    value: WatchStatus.toWatch, label: Text('To Watch')),
                ButtonSegment(
                    value: WatchStatus.watching, label: Text('Watching')),
                ButtonSegment(
                    value: WatchStatus.watched, label: Text('Watched')),
              ],
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Rating: ${_rating.toStringAsFixed(1)} ⭐'),
                Expanded(
                  child: Slider(
                    value: _rating,
                    min: 0,
                    max: 5,
                    divisions: 10,
                    onChanged: (v) => setState(() => _rating = v),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Personal Notes'),
            ),
            const Divider(height: 24),
            MultiReminderPicker(
              reminders: _reminders,
              onChanged: (list) => setState(() => _reminders = list),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Watchlist Item'),
            ),
          ],
        ),
      ),
    );
  }
}
