import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantogether/app/app.dart';
import 'package:plantogether/core/services/local_notification_service.dart';
import 'package:plantogether/core/storage/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.instance.init();
  await LocalNotificationService.instance.init();
  runApp(const ProviderScope(child: PlanTogetherApp()));
}
