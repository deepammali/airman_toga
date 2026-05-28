class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'TOGA';
  static const String appTagline = 'AI-Powered Pilot Learning';
  static const String companyName = 'AIRMAN Aeronautics';

  // Mock API Base
  static const String apiBase = 'https://api.airman.aero/v1';

  // Hive Box Names
  static const String notesBox = 'study_notes';
  static const String sessionBox = 'session';
  static const String logbookBox = 'logbook_entries';

  // SharedPreferences Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyCadetId = 'cadet_id';
  static const String keyMockToken = 'mock_jwt_token';
  static const String keyThemeMode = 'theme_dark_mode';

  // Mock JWT
  static const String mockJwt =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJhcmp1bl9tZW5vbiIsInJvbGUiOiJjYWRldCIsImV4cCI6OTk5OTk5OTk5OX0.mock_signature';

  // Routes
  static const String routeLogin = '/';
  static const String routeDashboard = '/dashboard';
  static const String routeStudy = '/study';
  static const String routeSubjectDetail = '/study/:subjectId';
  static const String routeChapter = '/study/:subjectId/chapter';
  static const String routeNotes = '/notes';
  static const String routeLogbook = '/logbook';
  static const String routeNotifications = '/notifications';
  static const String routeProfile = '/profile';
  static const String routeLearn = '/learn';
  static const String routeQuiz = '/study/:subjectId/quiz';
  static const String routeFlashcards = '/study/:subjectId/flashcards';

  // Pagination
  static const int pageSize = 20;

  // Sync Delays (ms)
  static const int mockApiDelayMs = 150;
  static const int syncDelayMs = 300;
  static const int syncFailProbability = 30; // 30% chance of failure for demo
}
