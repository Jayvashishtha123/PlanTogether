import 'package:hive/hive.dart';
import 'package:plantogether/core/storage/hive_service.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';

class EventLocalDataSource {
  EventLocalDataSource(this._hiveService);

  final HiveService _hiveService;

  Box<Map> get _box => _hiveService.eventsBox;

  Future<List<EventModel>> getAllEvents() async {
    return _box.values
        .map((item) => EventModel.fromMap(Map<String, dynamic>.from(item)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<EventModel?> getById(String eventId) async {
    final data = _box.get(eventId);
    if (data == null) {
      return null;
    }
    return EventModel.fromMap(Map<String, dynamic>.from(data));
  }

  Future<void> upsert(EventModel event) async {
    await _box.put(event.id, event.toMap());
  }

  Future<void> delete(String eventId) async {
    await _box.delete(eventId);
  }
}
