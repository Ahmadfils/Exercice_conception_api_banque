import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/domain/client_session_provider.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/deposits/presentation/operations_hub_screen.dart';
import '../features/deposits/presentation/operation_screens.dart';
import '../features/deposits/presentation/operation_result_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/history/presentation/operation_detail_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/pin_management/presentation/change_pin_screen.dart';
import '../features/edge_cloud/presentation/edge_status_screen.dart';
import '../features/fraud_monitoring/presentation/fraud_alert_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/administration/presentation/admin_screen.dart';
import '../shared/models/bank_models.dart';
import 'shell_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final sessionNotifier = ValueNotifier<AsyncValue<ClientSessionState>>(
    ref.watch(clientSessionProvider),
  );

  ref.listen<AsyncValue<ClientSessionState>>(clientSessionProvider, (_, next) {
    sessionNotifier.value = next;
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: sessionNotifier,
    redirect: (context, state) {
      final sessionState = sessionNotifier.value;
      final session = sessionState.valueOrNull;
      final isAuthenticated = session != null && session.hasValidToken;

      final isSplash = state.matchedLocation == '/splash';
      final isLoggingIn = state.matchedLocation == '/login';

      if (sessionState.isLoading) {
        return null;
      }

      // Si non connecté et pas sur login/splash -> rediriger vers /login
      if (!isAuthenticated && !isLoggingIn && !isSplash) {
        return '/login';
      }

      // Si déjà authentifié et sur /login -> aller au /dashboard
      if (isAuthenticated && isLoggingIn) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // ─── Shell principal avec BottomNavigationBar ─────────────────
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/operations',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: OperationsHubScreen(),
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HistoryScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),

      // ─── Routes plein écran (opérations, détails, configurations) ──
      GoRoute(
        path: '/deposit',
        builder: (context, state) => const DepositScreen(),
      ),
      GoRoute(
        path: '/withdraw',
        builder: (context, state) => const WithdrawScreen(),
      ),
      GoRoute(
        path: '/transfer',
        builder: (context, state) => const TransferScreen(),
      ),
      GoRoute(
        path: '/operation-result',
        builder: (context, state) {
          final extra = state.extra as EdgeCloudStatus?;
          return OperationResultScreen(status: extra);
        },
      ),
      GoRoute(
        path: '/operation-detail',
        builder: (context, state) {
          final op = state.extra as BankOperation;
          return OperationDetailScreen(operation: op);
        },
      ),
      GoRoute(
        path: '/change-pin',
        builder: (context, state) => const ChangePinScreen(),
      ),
      GoRoute(
        path: '/edge-status',
        builder: (context, state) => const EdgeStatusScreen(),
      ),
      GoRoute(
        path: '/fraud-alert',
        builder: (context, state) => const FraudAlertScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
    ],
  );
});
