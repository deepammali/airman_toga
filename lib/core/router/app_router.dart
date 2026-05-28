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
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/study/presentation/study_subjects_screen.dart';
import '../../features/study/presentation/subject_detail_screen.dart';
import '../../features/study/presentation/chapter_content_screen.dart';
import '../../features/study/presentation/quiz_screen.dart';
import '../../features/study/models/study_subject.dart';
import '../../features/study/presentation/flashcard_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Notifier that triggers GoRouter redirect re-evaluation when auth state changes.
/// This avoids recreating the entire GoRouter instance on every auth transition.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.routeLogin,
    debugLogDiagnostics: false,
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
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

      // Shell route — screens with bottom nav bar
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          final location = state.matchedLocation;
          int index = 0;
          if (location.startsWith('/study') || location.startsWith('/learn')) {
            index = 1;
          }
          if (location.startsWith('/profile')) index = 2;
          return MainScaffold(currentIndex: index, child: child);
        },
        routes: [
          GoRoute(
            path: AppConstants.routeDashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppConstants.routeStudy,
            builder: (context, state) => const StudySubjectsScreen(),
          ),
          GoRoute(
            path: AppConstants.routeProfile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // Full-screen routes — no bottom nav bar
      GoRoute(
        path: '${AppConstants.routeStudy}/:subjectId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => SubjectDetailScreen(
          subjectId: state.pathParameters['subjectId']!,
        ),
      ),
      GoRoute(
        path: AppConstants.routeChapter,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => ChapterContentScreen(
          subjectId: state.pathParameters['subjectId']!,
          chapter: state.extra as Chapter,
        ),
      ),
      GoRoute(
        path: AppConstants.routeQuiz,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => QuizScreen(
          subjectId: state.pathParameters['subjectId']!,
          subjectName: state.uri.queryParameters['name'] ?? 'Quiz',
        ),
      ),
      GoRoute(
        path: AppConstants.routeFlashcards,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => FlashcardScreen(
          subjectId: state.pathParameters['subjectId']!,
          subjectName: state.uri.queryParameters['name'] ?? 'Flashcards',
        ),
      ),
      GoRoute(
        path: AppConstants.routeNotes,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotesScreen(),
      ),
      GoRoute(
        path: AppConstants.routeLogbook,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LogbookScreen(),
      ),
      GoRoute(
        path: AppConstants.routeNotifications,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
