import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/presentation/providers/event_providers.dart';
import 'package:plantogether/features/shared/presentation/widgets/app_scaffold.dart';
import 'package:plantogether/features/shared/presentation/widgets/empty_state.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(activeEventsProvider);

    final notes = events
        .expand((event) => event.notes.map((note) => (event, note)))
        .where((entry) {
          final q = _query.toLowerCase();
          if (q.isEmpty) return true;
          return entry.$2.title.toLowerCase().contains(q) ||
              entry.$2.body.toLowerCase().contains(q);
        })
        .toList();

    return AppScaffold(
      currentPath: '/notes',
      title: 'Notes',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search notes',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const EmptyState(
                    icon: Icons.note_alt_outlined,
                    title: 'No Notes Found',
                    subtitle:
                        'Capture quick notes, checklists, and meeting notes for each event.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: notes.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final event = notes[index].$1;
                      final note = notes[index].$2;
                      return Card(
                        child: ListTile(
                          title: Text(note.title),
                          subtitle: Text('${event.name}\n${note.body}'),
                          isThreeLine: true,
                          trailing: Chip(label: Text(note.type.name)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteSheet(context, events),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('New Note'),
      ),
    );
  }

  Future<void> _showAddNoteSheet(
    BuildContext context,
    List<EventModel> events,
  ) async {
    if (events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create an event before adding notes.')),
      );
      return;
    }

    final title = TextEditingController();
    final body = TextEditingController();
    var type = NoteType.quickNote;
    var selectedEvent = events.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<EventModel>(
                    initialValue: selectedEvent,
                    decoration: const InputDecoration(labelText: 'Event'),
                    items: events
                        .map(
                          (event) => DropdownMenuItem(
                            value: event,
                            child: Text(event.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setModalState(() => selectedEvent = value!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(labelText: 'Note title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: body,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Markdown content'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<NoteType>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Note type'),
                    items: NoteType.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setModalState(() => type = value!),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      if (title.text.trim().isEmpty || body.text.trim().isEmpty) {
                        return;
                      }
                      await ref.read(eventListControllerProvider.notifier).addNote(
                            eventId: selectedEvent.id,
                            title: title.text.trim(),
                            body: body.text.trim(),
                            type: type,
                          );
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Save Note'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
