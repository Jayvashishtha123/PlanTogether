import 'package:plantogether/features/events/domain/entities/event.dart';

abstract class EventRepository {
  Future<List<EventModel>> getEvents({bool includeArchived = true});
  Future<EventModel?> getEventById(String eventId);
  Future<void> upsertEvent(EventModel event);
  Future<void> deleteEvent(String eventId);
  Future<void> archiveEvent(String eventId);
  Future<void> unarchiveEvent(String eventId);
}
