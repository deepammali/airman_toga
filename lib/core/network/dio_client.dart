import 'dart:math';
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

/// Dio HTTP client configured for mock FastAPI backend.
/// In production, remove MockInterceptor and point baseUrl to real FastAPI.
class DioClient {
  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBase,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      _AuthInterceptor(),
      _MockInterceptor(),
      _ErrorInterceptor(),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => _logDio('[DIO] $obj'),
      ),
    ]);

    return dio;
  }

  // ignore: avoid_print
  static void _logDio(String msg) => print(msg);
}

/// Attaches Bearer token to every request
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // In production, read token from SecureStorage
    options.headers['Authorization'] = 'Bearer ${AppConstants.mockJwt}';
    handler.next(options);
  }
}

/// Simulates FastAPI responses with artificial delay
class _MockInterceptor extends Interceptor {
  final _random = Random();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future.delayed(
      Duration(milliseconds: AppConstants.mockApiDelayMs + _random.nextInt(400)),
    );
    // Return mock data based on path
    final mockData = _getMockData(options.path, options.method);
    if (mockData != null) {
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: mockData,
        ),
      );
    } else {
      handler.next(options);
    }
  }

  dynamic _getMockData(String path, String method) {
    if (path.contains('/auth/login')) return _mockLoginResponse();
    if (path.contains('/toga/cadet/me')) return _mockCadetProfile();
    if (path.contains('/toga/cadet/dashboard')) return _mockDashboard();
    if (path.contains('/toga/study/subjects') && !path.contains('/subjects/')) {
      return _mockStudySubjects();
    }
    if (path.contains('/toga/study/subjects/')) return _mockSubjectDetail(path);
    if (path.contains('/toga/logbook/summary')) return _mockLogbookSummary();
    if (path.contains('/toga/notifications') && method == 'GET') {
      return _mockNotifications();
    }
    return null;
  }

  Map<String, dynamic> _mockLoginResponse() => {
        'access_token': AppConstants.mockJwt,
        'token_type': 'bearer',
        'cadet_id': 'arjun_menon_001',
        'name': 'Arjun Menon',
        'role': 'cadet',
      };

  Map<String, dynamic> _mockCadetProfile() => {
        'id': 'arjun_menon_001',
        'name': 'Arjun Menon',
        'role': 'Cadet',
        'course': 'PPL',
        'training_stage': 'Navigation Phase',
        'license_number': null,
        'avatar_url': null,
        'fto': {
          'id': 'fto_001',
          'name': 'AIRMAN Flight Academy',
          'location': 'Chennai, TN',
          'logo_url': null,
        },
        'instructor': {
          'id': 'ins_001',
          'name': 'Capt. R. Sharma',
          'rank': 'Captain',
          'license': 'ATPL-IND-001234',
          'avatar_url': null,
        },
        'base': 'Chennai',
        'enrollment_date': '2025-08-01',
      };

  Map<String, dynamic> _mockDashboard() => {
        'cadet_name': 'Arjun Menon',
        'course': 'PPL',
        'training_stage': 'Navigation Phase',
        'assigned_fto': 'AIRMAN Flight Academy',
        'assigned_instructor': 'Capt. R. Sharma',
        'overall_study_progress': 64,
        'upcoming_flight': {
          'aircraft': 'Cessna 172',
          'date': '2026-06-02',
          'time': '07:30 AM',
          'lesson': 'Navigation Exercise',
          'route': 'VOMM - Training Area - VOMM',
        },
        'logbook': {
          'total_hours': 42.5,
          'solo_hours': 6.2,
          'dual_hours': 36.3,
          'last_flight': '2026-05-10',
        },
        'notifications_unread': 3,
        'weather': {
          'airport_code': 'VOMM',
          'location': 'Chennai, India',
          'temperature': 37,
          'condition': 'Marginal VFR',
          'pressure': 1004,
          'wind': '120°/13 KT',
          'visibility': '6000 m',
          'cloud': 'FEW 2000 ft',
          'time': '10:00Z',
          'weather_icon': 'partly_cloudy',
        },
        'study_streak': 1,
        'focus_time_mins': 0,
        'advisory_count': 8,
        'information_count': 33,
        'active_upcoming': 41,
      };

  List<Map<String, dynamic>> _mockStudySubjects() => [
        {
          'id': 'sub_air_reg',
          'subject': 'Air Regulations',
          'progress': 100,
          'lessons_completed': 30,
          'total_lessons': 30,
          'quiz_score': 92,
          'status': 'Completed',
          'color_hex': '#22C55E',
          'icon': 'gavel',
        },
        {
          'id': 'sub_met',
          'subject': 'Meteorology',
          'progress': 72,
          'lessons_completed': 18,
          'total_lessons': 25,
          'quiz_score': 81,
          'status': 'In Progress',
          'color_hex': '#3B82F6',
          'icon': 'cloud',
        },
        {
          'id': 'sub_nav',
          'subject': 'Navigation',
          'progress': 55,
          'lessons_completed': 11,
          'total_lessons': 20,
          'quiz_score': 74,
          'status': 'In Progress',
          'color_hex': '#8B5CF6',
          'icon': 'explore',
        },
        {
          'id': 'sub_tech_gen',
          'subject': 'Technical General',
          'progress': 40,
          'lessons_completed': 8,
          'total_lessons': 20,
          'quiz_score': 68,
          'status': 'In Progress',
          'color_hex': '#F97316',
          'icon': 'settings',
        },
        {
          'id': 'sub_tech_spec',
          'subject': 'Technical Specific',
          'progress': 0,
          'lessons_completed': 0,
          'total_lessons': 15,
          'quiz_score': 0,
          'status': 'Not Started',
          'color_hex': '#94A3B8',
          'icon': 'build',
        },
        {
          'id': 'sub_air_nav',
          'subject': 'Air Navigation',
          'progress': 85,
          'lessons_completed': 17,
          'total_lessons': 20,
          'quiz_score': 88,
          'status': 'In Progress',
          'color_hex': '#D4A94E',
          'icon': 'flight',
        },
        {
          'id': 'sub_rtr',
          'subject': 'RTR / Communication',
          'progress': 30,
          'lessons_completed': 6,
          'total_lessons': 20,
          'quiz_score': 55,
          'status': 'In Progress',
          'color_hex': '#EC4899',
          'icon': 'radio',
        },
      ];

  Map<String, dynamic> _mockSubjectDetail(String path) {
    final id = path.split('/').last;
    // Return subject-specific data based on ID
    final subjectMap = _mockStudySubjects().firstWhere(
      (s) => s['id'] == id,
      orElse: () => _mockStudySubjects().first,
    );
    return {
      'id': id,
      'subject': subjectMap['subject'],
      'progress': subjectMap['progress'],
      'lessons_completed': subjectMap['lessons_completed'],
      'total_lessons': subjectMap['total_lessons'],
      'quiz_score': subjectMap['quiz_score'],
      'status': subjectMap['status'],
      'color_hex': subjectMap['color_hex'],
      'icon': subjectMap['icon'],
      'description': _subjectDescription(id),
      'chapters': _subjectChapters(id),
    };
  }

  String _subjectDescription(String id) {
    const descriptions = {
      'sub_air_reg': 'Comprehensive study of aviation law, DGCA regulations, and air traffic rules governing Indian airspace.',
      'sub_met': 'Study of atmospheric phenomena including weather patterns, clouds, pressure systems, and their impact on aviation safety.',
      'sub_nav': 'Principles of air navigation including map reading, dead reckoning, radio navigation, and GPS systems.',
      'sub_tech_gen': 'General technical knowledge covering aircraft systems, engines, and principles of flight.',
      'sub_tech_spec': 'Type-specific technical knowledge for Cessna 172 aircraft systems and performance.',
      'sub_air_nav': 'Advanced air navigation techniques including flight planning, fuel calculations, and route optimization.',
      'sub_rtr': 'Radio telephony procedures, communication protocols, and phraseology for aviation.',
    };
    return descriptions[id] ?? 'Subject description not available.';
  }

  List<Map<String, dynamic>> _subjectChapters(String id) {
    const chaptersMap = {
      'sub_met': [
        {'id': 'ch_001', 'chapter': 'Atmosphere', 'completed': true, 'duration_mins': 45},
        {'id': 'ch_002', 'chapter': 'Pressure Systems', 'completed': true, 'duration_mins': 60},
        {'id': 'ch_003', 'chapter': 'Wind Patterns', 'completed': true, 'duration_mins': 50},
        {'id': 'ch_004', 'chapter': 'Clouds and Precipitation', 'completed': false, 'duration_mins': 55},
        {'id': 'ch_005', 'chapter': 'Thunderstorms', 'completed': false, 'duration_mins': 70},
        {'id': 'ch_006', 'chapter': 'Icing Conditions', 'completed': false, 'duration_mins': 40},
        {'id': 'ch_007', 'chapter': 'Visibility and Fog', 'completed': false, 'duration_mins': 35},
      ],
      'sub_air_reg': [
        {'id': 'ch_101', 'chapter': 'DGCA Regulations', 'completed': true, 'duration_mins': 50},
        {'id': 'ch_102', 'chapter': 'Air Traffic Rules', 'completed': true, 'duration_mins': 55},
        {'id': 'ch_103', 'chapter': 'Licensing Requirements', 'completed': true, 'duration_mins': 40},
        {'id': 'ch_104', 'chapter': 'Airspace Classification', 'completed': true, 'duration_mins': 45},
        {'id': 'ch_105', 'chapter': 'International Conventions', 'completed': true, 'duration_mins': 60},
      ],
      'sub_nav': [
        {'id': 'ch_201', 'chapter': 'Map Reading', 'completed': true, 'duration_mins': 50},
        {'id': 'ch_202', 'chapter': 'Dead Reckoning', 'completed': true, 'duration_mins': 55},
        {'id': 'ch_203', 'chapter': 'Radio Navigation', 'completed': false, 'duration_mins': 60},
        {'id': 'ch_204', 'chapter': 'GPS Navigation', 'completed': false, 'duration_mins': 45},
      ],
    };
    return List<Map<String, dynamic>>.from(
      chaptersMap[id] ?? [
        {'id': 'ch_def_1', 'chapter': 'Introduction', 'completed': false, 'duration_mins': 30},
        {'id': 'ch_def_2', 'chapter': 'Core Concepts', 'completed': false, 'duration_mins': 45},
        {'id': 'ch_def_3', 'chapter': 'Advanced Topics', 'completed': false, 'duration_mins': 50},
      ],
    );
  }

  Map<String, dynamic> _mockLogbookSummary() => {
        'total_hours': 42.5,
        'dual_hours': 36.3,
        'solo_hours': 6.2,
        'night_hours': 2.5,
        'instrument_hours': 0.0,
        'last_flight': '2026-05-10',
        'recency_status': 'Current',
        'recent_entries': [
          {
            'id': 'log_001',
            'date': '2026-05-10',
            'aircraft': 'C172',
            'registration': 'VT-AMA',
            'route': 'VOMM - Training Area - VOMM',
            'duration': 1.2,
            'lesson': 'Navigation Exercise',
            'type': 'dual',
            'remarks': 'Good situational awareness. Improve altitude holding.',
          },
          {
            'id': 'log_002',
            'date': '2026-05-07',
            'aircraft': 'C172',
            'registration': 'VT-AMA',
            'route': 'VOMM - VOMM',
            'duration': 0.8,
            'lesson': 'Solo Circuit Practice',
            'type': 'solo',
            'remarks': 'First supervised solo. Excellent.',
          },
          {
            'id': 'log_003',
            'date': '2026-05-03',
            'aircraft': 'C172',
            'registration': 'VT-AMB',
            'route': 'VOMM - VOCB - VOMM',
            'duration': 1.5,
            'lesson': 'Cross Country Navigation',
            'type': 'dual',
            'remarks': 'Track keeping needs improvement.',
          },
          {
            'id': 'log_004',
            'date': '2026-04-28',
            'aircraft': 'C172',
            'registration': 'VT-AMA',
            'route': 'VOMM - VOMM',
            'duration': 1.0,
            'lesson': 'Circuit Training',
            'type': 'dual',
            'remarks': 'Landing technique improving.',
          },
        ],
      };

  List<Map<String, dynamic>> _mockNotifications() => [
        {
          'id': 'notif_001',
          'title': 'Upcoming Flight',
          'message': 'Navigation Exercise scheduled for 02 Jun 2026 at 07:30 AM in Cessna 172.',
          'type': 'flight_reminder',
          'time': '2026-05-28T09:00:00Z',
          'is_read': false,
        },
        {
          'id': 'notif_002',
          'title': 'Study Reminder',
          'message': 'You have not studied Meteorology in 3 days. Continue where you left off.',
          'type': 'study_reminder',
          'time': '2026-05-28T07:00:00Z',
          'is_read': false,
        },
        {
          'id': 'notif_003',
          'title': 'FTO Update',
          'message': 'AIRMAN Flight Academy has updated your training schedule for June 2026.',
          'type': 'fto_update',
          'time': '2026-05-27T15:30:00Z',
          'is_read': false,
        },
        {
          'id': 'notif_004',
          'title': 'Instructor Feedback',
          'message': 'Capt. R. Sharma added feedback for your 10 May flight session.',
          'type': 'instructor_feedback',
          'time': '2026-05-27T10:00:00Z',
          'is_read': true,
        },
        {
          'id': 'notif_005',
          'title': 'Sync Complete',
          'message': 'Your study notes have been synced to TOGA cloud successfully.',
          'type': 'sync_status',
          'time': '2026-05-26T20:00:00Z',
          'is_read': true,
        },
      ];
}

/// Maps Dio errors to AppExceptions
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final appEx = _mapError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: appEx,
        message: appEx.message,
        type: err.type,
      ),
    );
  }

  NetworkException _mapError(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException.timeout();
      case DioExceptionType.connectionError:
        return NetworkException.noConnection();
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode;
        final detail = err.response?.data?['detail'] as String?;
        if (status == 401) return NetworkException('Unauthorized', statusCode: 401, code: 'UNAUTHORIZED');
        if (status == 404) return NetworkException('Resource not found', statusCode: 404, code: 'NOT_FOUND');
        return NetworkException.serverError(detail);
      default:
        return NetworkException.serverError();
    }
  }
}
