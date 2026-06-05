import 'package:plantogether/features/events/data/datasources/event_local_datasource.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/domain/repositories/event_repository.dart';

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._localDataSource);

  final EventLocalDataSource _localDataSource;

  @override
  Future<void> archiveEvent(String eventId) async {
    final event = await _localDataSource.getById(eventId);
    if (event == null) {
      return;
    }
    await _localDataSource.upsert(event.copyWith(archivedAt: DateTime.now()));
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    await _localDataSource.delete(eventId);
  }

  @override
  Future<EventModel?> getEventById(String eventId) {
    return _localDataSource.getById(eventId);
  }

  @override
  Future<List<EventModel>> getEvents({bool includeArchived = true}) async {
    final items = await _localDataSource.getAllEvents();
    if (includeArchived) {
      return items;
    }
    return items.where((item) => !item.isArchived).toList();
  }

  @override
  Future<void> unarchiveEvent(String eventId) async {
    final event = await _localDataSource.getById(eventId);
    if (event == null) {
      return;
    }
    await _localDataSource.upsert(event.copyWith(archivedAt: null));
  }

  @override
  Future<void> upsertEvent(EventModel event) async {
    await _localDataSource.upsert(event);
  }
}
