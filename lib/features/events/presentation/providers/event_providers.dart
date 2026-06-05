import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantogether/core/storage/hive_service.dart';
import 'package:plantogether/features/events/data/datasources/event_local_datasource.dart';
import 'package:plantogether/features/events/data/repositories/event_repository_impl.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/domain/repositories/event_repository.dart';
import 'package:uuid/uuid.dart';

final eventLocalDataSourceProvider = Provider<EventLocalDataSource>((ref) {
  return EventLocalDataSource(HiveService.instance);
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  final dataSource = ref.watch(eventLocalDataSourceProvider);
  return EventRepositoryImpl(dataSource);
});

final showArchivedEventsProvider = StateProvider<bool>((ref) => false);

class EventListController extends AsyncNotifier<List<EventModel>> {
  @override
  Future<List<EventModel>> build() async {
    return ref.watch(eventRepositoryProvider).getEvents(includeArchived: true);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(eventRepositoryProvider).getEvents(includeArchived: true),
    );
  }

  Future<void> saveEvent(EventModel event) async {
    await ref.read(eventRepositoryProvider).upsertEvent(event);
    await refresh();
  }

  Future<void> createEvent({
    required String name,
    required EventType type,
    required DateTime startDate,
    required DateTime endDate,
    required double budgetGoal,
    String? description,
    String? location,
    String? coverImagePath,
  }) async {
    const uuid = Uuid();
    final owner = EventMember(
      id: uuid.v4(),
      name: 'You',
      role: MemberRole.owner,
    );

    final event = EventModel(
      id: uuid.v4(),
      name: name,
      description: description,
      type: type,
      startDate: startDate,
      endDate: endDate,
      location: location,
      budgetGoal: budgetGoal,
      coverImagePath: coverImagePath,
      createdAt: DateTime.now(),
      members: [owner],
      tasks: const [],
      polls: const [],
      expenses: const [],
      notes: const [],
      documents: const [],
      milestones: const [],
    );

    await saveEvent(event);
  }

  Future<void> deleteEvent(String eventId) async {
    await ref.read(eventRepositoryProvider).deleteEvent(eventId);
    await refresh();
  }

  Future<void> archiveEvent(String eventId) async {
    await ref.read(eventRepositoryProvider).archiveEvent(eventId);
    await refresh();
  }

  Future<void> unarchiveEvent(String eventId) async {
    await ref.read(eventRepositoryProvider).unarchiveEvent(eventId);
    await refresh();
  }

  Future<void> addTask({
    required String eventId,
    required String title,
    required TaskPriority priority,
    DateTime? dueDate,
  }) async {
    final event = await ref.read(eventRepositoryProvider).getEventById(eventId);
    if (event == null) {
      return;
    }

    const uuid = Uuid();
    final task = EventTask(
      id: uuid.v4(),
      title: title,
      priority: priority,
      status: TaskStatus.pending,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );

    await saveEvent(event.copyWith(tasks: [...event.tasks, task]));
  }

  Future<void> addExpense({
    required String eventId,
    required String title,
    required double amount,
    required ExpenseCategory category,
    required String paidByMemberId,
    DateTime? date,
  }) async {
    final event = await ref.read(eventRepositoryProvider).getEventById(eventId);
    if (event == null) {
      return;
    }

    const uuid = Uuid();
    final expense = EventExpense(
      id: uuid.v4(),
      title: title,
      amount: amount,
      category: category,
      paidByMemberId: paidByMemberId,
      date: date ?? DateTime.now(),
    );

    await saveEvent(event.copyWith(expenses: [...event.expenses, expense]));
  }

  Future<void> addNote({
    required String eventId,
    required String title,
    required String body,
    required NoteType type,
  }) async {
    final event = await ref.read(eventRepositoryProvider).getEventById(eventId);
    if (event == null) {
      return;
    }

    const uuid = Uuid();
    final note = EventNote(
      id: uuid.v4(),
      title: title,
      body: body,
      type: type,
      createdAt: DateTime.now(),
    );

    await saveEvent(event.copyWith(notes: [...event.notes, note]));
  }
}

final eventListControllerProvider =
    AsyncNotifierProvider<EventListController, List<EventModel>>(
      EventListController.new,
    );

final activeEventsProvider = Provider<List<EventModel>>((ref) {
  return ref.watch(eventListControllerProvider).maybeWhen(
    data: (items) => items.where((event) => !event.isArchived).toList(),
    orElse: () => const [],
  );
});

final archivedEventsProvider = Provider<List<EventModel>>((ref) {
  return ref.watch(eventListControllerProvider).maybeWhen(
    data: (items) => items.where((event) => event.isArchived).toList(),
    orElse: () => const [],
  );
});

final analyticsProvider = Provider<GlobalAnalytics>((ref) {
  final events = ref.watch(eventListControllerProvider).maybeWhen(
    data: (items) => items,
    orElse: () => const <EventModel>[],
  );
  return GlobalAnalytics.fromEvents(events);
});
