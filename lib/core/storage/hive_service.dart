import 'package:hive_flutter/hive_flutter.dart';
import 'package:plantogether/core/constants/hive_boxes.dart';

class HiveService {
  HiveService._();

  static final HiveService instance = HiveService._();

  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<Map>(HiveBoxes.events),
      Hive.openBox<Map>(HiveBoxes.appMeta),
    ]);
  }

  Box<Map> get eventsBox => Hive.box<Map>(HiveBoxes.events);
  Box<Map> get appMetaBox => Hive.box<Map>(HiveBoxes.appMeta);
}
