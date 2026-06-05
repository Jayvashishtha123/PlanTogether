import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantogether/app/router.dart';
import 'package:plantogether/app/theme/app_theme.dart';
import 'package:plantogether/features/settings/presentation/providers/theme_mode_provider.dart';

class PlanTogetherApp extends ConsumerWidget {
  const PlanTogetherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'PlanTogether',
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
