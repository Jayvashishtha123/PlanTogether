import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/presentation/providers/event_providers.dart';

class EventEditorScreen extends ConsumerStatefulWidget {
  const EventEditorScreen({this.eventId, super.key});

  final String? eventId;

  @override
  ConsumerState<EventEditorScreen> createState() => _EventEditorScreenState();
}

class _EventEditorScreenState extends ConsumerState<EventEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController(text: '1000');

  EventType _selectedType = EventType.trip;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 2));
  bool _hydrated = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventListControllerProvider).valueOrNull ?? const <EventModel>[];
    final existing = _findExisting(events, widget.eventId);
    final editing = existing != null;

    if (!_hydrated && existing != null) {
      _nameCtrl.text = existing.name;
      _descriptionCtrl.text = existing.description ?? '';
      _locationCtrl.text = existing.location ?? '';
      _budgetCtrl.text = existing.budgetGoal.toStringAsFixed(0);
      _selectedType = existing.type;
      _startDate = existing.startDate;
      _endDate = existing.endDate;
      _hydrated = true;
    }

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Event' : 'Create Event')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Event Name'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionCtrl,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<EventType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: 'Event Type'),
                items: EventType.values
                    .map((type) => DropdownMenuItem(value: type, child: Text(type.name)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budgetCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Budget Goal'),
                validator: (value) {
                  final parsed = double.tryParse(value ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid budget';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _DateField(
                label: 'Start Date',
                value: _startDate,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _startDate,
                  );
                  if (picked != null) {
                    setState(() => _startDate = picked);
                  }
                },
              ),
              const SizedBox(height: 12),
              _DateField(
                label: 'End Date',
                value: _endDate,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: _startDate,
                    lastDate: DateTime(2100),
                    initialDate: _endDate,
                  );
                  if (picked != null) {
                    setState(() => _endDate = picked);
                  }
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) {
                    return;
                  }

                  final controller = ref.read(eventListControllerProvider.notifier);
                  final budget = double.parse(_budgetCtrl.text.trim());

                  if (existing != null) {
                    await controller.saveEvent(
                      existing.copyWith(
                        name: _nameCtrl.text.trim(),
                        description: _descriptionCtrl.text.trim(),
                        location: _locationCtrl.text.trim(),
                        type: _selectedType,
                        startDate: _startDate,
                        endDate: _endDate,
                        budgetGoal: budget,
                      ),
                    );
                  } else {
                    await controller.createEvent(
                      name: _nameCtrl.text.trim(),
                      description: _descriptionCtrl.text.trim(),
                      location: _locationCtrl.text.trim(),
                      type: _selectedType,
                      startDate: _startDate,
                      endDate: _endDate,
                      budgetGoal: budget,
                    );
                  }

                  if (context.mounted) {
                    context.pop();
                  }
                },
                child: Text(editing ? 'Save Changes' : 'Create Event'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  EventModel? _findExisting(List<EventModel> events, String? id) {
    if (id == null) {
      return null;
    }
    for (final event in events) {
      if (event.id == id) {
        return event;
      }
    }
    return null;
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text('${value.year}-${value.month}-${value.day}'),
      ),
    );
  }
}
