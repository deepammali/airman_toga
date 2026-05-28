import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/logbook/presentation/logbook_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/study/presentation/study_subjects_screen.dart';
import '../../features/study/presentation/subject_detail_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.routeLogin,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isLoginRoute = state.matchedLocation == AppConstants.routeLogin;
      final isInitial = authState.status == AuthStatus.initial;

      if (isInitial) return null; // Wait for session check
      if (!isLoggedIn && !isLoginRoute) return AppConstants.routeLogin;
      if (isLoggedIn && isLoginRoute) return AppConstants.routeDashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppConstants.routeLogin,
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          final location = state.matchedLocation;
          int index = 0;
          if (location.startsWith('/study')) index = 1;
          if (location.startsWith('/notes')) index = 2;
          if (location.startsWith('/logbook')) index = 3;
          if (location.startsWith('/notifications')) index = 4;
          return MainScaffold(child: child, currentIndex: index);
        },
        routes: [
          GoRoute(
            path: AppConstants.routeDashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppConstants.routeStudy,
            builder: (context, state) => const StudySubjectsScreen(),
            routes: [
              GoRoute(
                parentNavigatorKey: _rootNavigatorKey,
                path: ':subjectId',
                builder: (context, state) => SubjectDetailScreen(
                  subjectId: state.pathParameters['subjectId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppConstants.routeNotes,
            builder: (context, state) => const NotesScreen(),
          ),
          GoRoute(
            path: AppConstants.routeLogbook,
            builder: (context, state) => const LogbookScreen(),
          ),
          GoRoute(
            path: AppConstants.routeNotifications,
            builder: (context, state) => const NotificationsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Center(
        child: Text(
          'Page not found: ${state.uri}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    ),
  );
});
