import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loovie_app/features/auth/presentation/pages/login_page.dart';
import 'package:loovie_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:loovie_app/features/finance/presentation/pages/transactions_page.dart';
import 'package:loovie_app/features/notes/presentation/pages/daily_notes_page.dart';
import 'package:loovie_app/features/work_log/presentation/pages/work_logs_page.dart';
import 'package:loovie_app/features/maps/presentation/pages/maps_page.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: authState.isAuthenticated ? '/dashboard' : '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn) {
        return '/login';
      }

      if (isLoggingIn) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/transactions',
        name: 'transactions',
        builder: (context, state) => const TransactionsPage(),
      ),
      GoRoute(
        path: '/daily-notes',
        name: 'daily_notes',
        builder: (context, state) => const DailyNotesPage(),
      ),
      GoRoute(
        path: '/work-logs',
        name: 'work_logs',
        builder: (context, state) => const WorkLogsPage(),
      ),
      GoRoute(
        path: '/maps',
        name: 'maps',
        builder: (context, state) => const MapsPage(),
      ),
    ],
  );
});

