import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/features/alerts/alerts_page.dart';
import 'package:monitor/features/auth/login_page.dart';
import 'package:monitor/features/auth/register_page.dart';
import 'package:monitor/features/auth/unified_auth_provider.dart';
import 'package:monitor/features/dashboard/dashboard_page.dart';
import 'package:monitor/features/monitoring/monitoring_page.dart';
import 'package:monitor/features/settings/setting_page.dart'; // Match actual file name
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  // Watch your actual Firebase and  microsoft Auth state provider
 final authState = ref.watch(unifiedAuthNotifierProvider);

  return GoRouter(
    initialLocation: '/login', // Initial location
    debugLogDiagnostics: true, // Keep this for debugging routing issues

    redirect: (context, state) {
      final isAuthenticated = authState.value != null; 
      final isLoggingIn = state.matchedLocation == '/login';
      final isRegistering = state.matchedLocation == '/register';

      // If not authenticated and not on login or register page,
      if (!isAuthenticated && !isLoggingIn && !isRegistering) {
        return '/login';
      }

      // If authenticated AND on the login page OR on the registration page,
      // redirect to the dashboard.
      if (isAuthenticated && (isLoggingIn || isRegistering)) {
        return '/dashboard';
      }

      // No redirect needed (user is authenticated and on an allowed page,
      // or not authenticated and on login/register page).
      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register', 
        builder: (context, state) => const RegistrationPage(),
      ),

      // Protected Routes
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/alerts',
        builder: (context, state) => const AlertsPage(),
      ),
      GoRoute(
        path: '/monitoring',
        builder: (context, state) => const MonitoringPage(),
      ),
      // Settings - Fixed the duplicate path issue
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}