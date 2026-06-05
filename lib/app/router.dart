import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:plantogether/features/budget/presentation/screens/budget_screen.dart';
import 'package:plantogether/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:plantogether/features/events/presentation/screens/event_editor_screen.dart';
import 'package:plantogether/features/events/presentation/screens/events_screen.dart';
import 'package:plantogether/features/notes/presentation/screens/notes_screen.dart';
import 'package:plantogether/features/tasks/presentation/screens/tasks_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/events',
        builder: (context, state) => const EventsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const EventEditorScreen(),
          ),
          GoRoute(
            path: ':eventId/edit',
            builder: (context, state) =>
                EventEditorScreen(eventId: state.pathParameters['eventId']),
          ),
        ],
      ),
      GoRoute(
        path: '/tasks',
        builder: (context, state) => const TasksScreen(),
      ),
      GoRoute(
        path: '/budget',
        builder: (context, state) => const BudgetScreen(),
      ),
      GoRoute(
        path: '/notes',
        builder: (context, state) => const NotesScreen(),
      ),
    ],
  );
});
