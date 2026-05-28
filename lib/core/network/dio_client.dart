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
      Duration(milliseconds: AppConstants.mockApiDelayMs + _random.nextInt(50)),
    );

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
    if (path.contains('/toga/study/subjects/') && path.endsWith('/quiz')) {
      final id = path.split('/')[4]; // /toga/study/subjects/sub_met/quiz
      return _mockQuizQuestions(id);
    }
    if (path.contains('/toga/study/subjects/')) return _mockSubjectDetail(path);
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
          'lessons_completed': 5,
          'total_lessons': 5,
          'quiz_score': 92,
          'status': 'Completed',
          'color_hex': '#22C55E',
          'icon': 'gavel',
        },
        {
          'id': 'sub_met',
          'subject': 'Meteorology',
          'progress': 43,
          'lessons_completed': 3,
          'total_lessons': 7,
          'quiz_score': 81,
          'status': 'In Progress',
          'color_hex': '#3B82F6',
          'icon': 'cloud',
        },
        {
          'id': 'sub_nav',
          'subject': 'Navigation',
          'progress': 50,
          'lessons_completed': 2,
          'total_lessons': 4,
          'quiz_score': 74,
          'status': 'In Progress',
          'color_hex': '#8B5CF6',
          'icon': 'explore',
        },
        {
          'id': 'sub_tech_gen',
          'subject': 'Technical General',
          'progress': 0,
          'lessons_completed': 0,
          'total_lessons': 3,
          'quiz_score': 68,
          'status': 'Not Started',
          'color_hex': '#F97316',
          'icon': 'settings',
        },
        {
          'id': 'sub_tech_spec',
          'subject': 'Technical Specific',
          'progress': 0,
          'lessons_completed': 0,
          'total_lessons': 3,
          'quiz_score': 0,
          'status': 'Not Started',
          'color_hex': '#94A3B8',
          'icon': 'build',
        },
        {
          'id': 'sub_air_nav',
          'subject': 'Air Navigation',
          'progress': 0,
          'lessons_completed': 0,
          'total_lessons': 3,
          'quiz_score': 88,
          'status': 'Not Started',
          'color_hex': '#D4A94E',
          'icon': 'flight',
        },
        {
          'id': 'sub_rtr',
          'subject': 'RTR / Communication',
          'progress': 0,
          'lessons_completed': 0,
          'total_lessons': 3,
          'quiz_score': 55,
          'status': 'Not Started',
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
        {
          'id': 'ch_001',
          'chapter': 'Atmosphere',
          'completed': true,
          'duration_mins': 45,
          'video_id': 'c1xLMaTUWCY',
          'content': 'The atmosphere is a mixture of gases that surrounds the Earth. It provides the air we breathe, protects us from harmful solar radiation, and helps regulate the Earth\'s temperature. Key layers include the troposphere, where most weather occurs, and the stratosphere.',
        },
        {
          'id': 'ch_002',
          'chapter': 'Pressure Systems',
          'completed': true,
          'duration_mins': 60,
          'video_id': 'EHPu_DzRfqA',
          'content': 'Atmospheric pressure is the weight of the air above a given point. High-pressure systems generally bring clear, calm weather, while low-pressure systems are often associated with clouds, wind, and precipitation. Understanding pressure altimetry is critical for pilots.',
        },
        {
          'id': 'ch_003',
          'chapter': 'Wind Patterns',
          'completed': true,
          'duration_mins': 50,
          'video_id': 'lkF0TQJO0bA',
          'content': 'Wind is the movement of air caused by differences in atmospheric pressure. The Coriolis force deflects wind to the right in the Northern Hemisphere, causing winds to flow parallel to isobars.'
        },
        {
          'id': 'ch_004',
          'chapter': 'Clouds and Precipitation',
          'completed': false,
          'duration_mins': 55,
          'video_id': 'EHPu_DzRfqA',
          'content': 'Clouds form when water vapor cools and condenses. Cumulus clouds indicate convective turbulence, while stratus clouds indicate stable air but poor visibility.'
        },
        {
          'id': 'ch_005',
          'chapter': 'Thunderstorms',
          'completed': false,
          'duration_mins': 70,
          'video_id': 'c1xLMaTUWCY',
          'content': 'Thunderstorms require three ingredients: moisture, instability, and lifting action. They go through three stages: cumulus, mature, and dissipating. Pilots must avoid them by at least 20 nautical miles.'
        },
        {
          'id': 'ch_006',
          'chapter': 'Icing Conditions',
          'completed': false,
          'duration_mins': 40,
          'video_id': 'lkF0TQJO0bA',
          'content': 'Structural icing severely degrades aircraft performance by destroying smooth airflow, increasing weight, and adding drag. Clear ice and rime ice are the primary threats.'
        },
        {
          'id': 'ch_007',
          'chapter': 'Visibility and Fog',
          'completed': false,
          'duration_mins': 35,
          'video_id': 'EHPu_DzRfqA',
          'content': 'Radiation fog forms on clear, calm nights when the ground cools rapidly. Advection fog forms when warm, moist air moves over a cold surface, typical in coastal areas.'
        },
      ],
      'sub_air_reg': [
        {
          'id': 'ch_101',
          'chapter': 'DGCA Regulations',
          'completed': true,
          'duration_mins': 50,
          'video_id': '_rnZaagadyo',
          'content': 'The Directorate General of Civil Aviation regulates all civil aviation activities in India. Key CARs (Civil Aviation Requirements) cover licensing, airworthiness, and flight operations.'
        },
        {
          'id': 'ch_102',
          'chapter': 'Air Traffic Rules',
          'completed': true,
          'duration_mins': 55,
          'video_id': 'EHPu_DzRfqA',
          'content': 'Right of way rules dictate that aircraft in distress always have priority. When two aircraft are converging, the one on the right has the right of way. Gliders and balloons have priority over powered aircraft.'
        },
        {
          'id': 'ch_103',
          'chapter': 'Licensing Requirements',
          'completed': true,
          'duration_mins': 40,
          'video_id': 'lkF0TQJO0bA',
          'content': 'To obtain a Commercial Pilot License (CPL), a cadet must log a minimum of 200 total flying hours, pass all required DGCA theory examinations, and clear a medical class 1 examination.'
        },
        {
          'id': 'ch_104',
          'chapter': 'Airspace Classification',
          'completed': true,
          'duration_mins': 45,
          'video_id': 'c1xLMaTUWCY',
          'content': 'Controlled airspace includes classes A, B, C, D, and E. Uncontrolled airspace is Class G. VFR flight rules change depending on the class of airspace the aircraft is operating in.'
        },
        {
          'id': 'ch_105',
          'chapter': 'International Conventions',
          'completed': true,
          'duration_mins': 60,
          'video_id': '_rnZaagadyo',
          'content': 'The Chicago Convention established ICAO (International Civil Aviation Organization). It set the foundation for international air laws, airspace sovereignty, and global standard practices.'
        },
      ],
      'sub_nav': [
        {
          'id': 'ch_201',
          'chapter': 'Map Reading',
          'completed': true,
          'duration_mins': 50,
          'video_id': 'lkF0TQJO0bA',
          'content': 'Topographical maps use contour lines, colors, and shading to represent terrain elevation. Prominent landmarks, water bodies, and man-made structures like highways and towers are critical for visual navigation.'
        },
        {
          'id': 'ch_202',
          'chapter': 'Dead Reckoning',
          'completed': true,
          'duration_mins': 55,
          'video_id': 'EHPu_DzRfqA',
          'content': 'Dead reckoning involves calculating your current position by using a previously known position, and advancing it based upon known speed, elapsed time, and true course.'
        },
        {
          'id': 'ch_203',
          'chapter': 'Radio Navigation',
          'completed': false,
          'duration_mins': 60,
          'video_id': '_rnZaagadyo',
          'content': 'VORs (Very High Frequency Omnidirectional Ranges) emit 360 radials. Pilots use VOR receivers to determine their bearing to or from the station, establishing position fixes.'
        },
        {
          'id': 'ch_204',
          'chapter': 'GPS Navigation',
          'completed': false,
          'duration_mins': 45,
          'video_id': 'c1xLMaTUWCY',
          'content': 'The Global Positioning System uses a constellation of 24+ satellites. A receiver needs signals from at least 4 satellites to accurately determine 3D position (latitude, longitude, altitude) and resolve timing errors.'
        },
      ],
    };
    return List<Map<String, dynamic>>.from(
      chaptersMap[id] ?? [
        {
          'id': 'ch_def_1',
          'chapter': 'Introduction',
          'completed': false,
          'duration_mins': 30,
          'video_id': 'Gg0TXNXqzCQ',
          'content': 'Welcome to the introductory module. Review the syllabus requirements and familiarize yourself with the core concepts before proceeding.'
        },
        {
          'id': 'ch_def_2',
          'chapter': 'Core Concepts',
          'completed': false,
          'duration_mins': 45,
          'video_id': '5ltjicXWezA',
          'content': 'This chapter covers the fundamental principles necessary for mastery of the subject matter. Ensure you complete the flashcards after this lesson.'
        },
        {
          'id': 'ch_def_3',
          'chapter': 'Advanced Topics',
          'completed': false,
          'duration_mins': 50,
          'video_id': '4jHl9hW2dDk',
          'content': 'Advanced scenarios and emergency procedures. This section tests your ability to synthesize knowledge from the entire curriculum.'
        },
      ],
    );
  }

  List<Map<String, dynamic>> _mockQuizQuestions(String id) {
    const questions = {
      'sub_met': [
        {
          'id': 'met_q1', 'question': 'What instrument is used to measure atmospheric pressure?',
          'options': ['Hygrometer', 'Barometer', 'Anemometer', 'Altimeter'],
          'correct_index': 1, 'explanation': 'A barometer measures atmospheric pressure. A hygrometer measures humidity, an anemometer measures wind speed.',
        },
        {
          'id': 'met_q2', 'question': 'The International Standard Atmosphere (ISA) sea-level temperature is:',
          'options': ['10°C', '15°C', '20°C', '25°C'],
          'correct_index': 1, 'explanation': 'ISA standard sea-level conditions: 15°C, 1013.25 hPa, density 1.225 kg/m³.',
        },
        {
          'id': 'met_q3', 'question': 'Cumulonimbus clouds are associated with:',
          'options': ['Drizzle', 'Fog', 'Thunderstorms', 'Stratus layers'],
          'correct_index': 2, 'explanation': 'Cumulonimbus (Cb) clouds produce thunderstorms, hail, severe turbulence, and lightning.',
        },
        {
          'id': 'met_q4', 'question': 'In a METAR, "BKN025" means:',
          'options': ['Broken clouds at 2,500 ft AGL', 'Broken clouds at 25,000 ft', 'Background noise at 25 dB', 'Broken runway at 25'],
          'correct_index': 0, 'explanation': 'BKN = Broken (5-7 oktas), 025 = 2,500 ft AGL. Cloud heights in METAR are in hundreds of feet AGL.',
        },
        {
          'id': 'met_q5', 'question': 'The temperature lapse rate in ISA is approximately:',
          'options': ['1°C per 1000 ft', '2°C per 1000 ft', '3°C per 1000 ft', '1.5°C per 1000 ft'],
          'correct_index': 1, 'explanation': 'ISA lapse rate is 1.98°C (≈2°C) per 1,000 ft up to the tropopause (36,090 ft).',
        },
      ],
      'sub_air_reg': [
        {
          'id': 'reg_q1', 'question': 'DGCA stands for:',
          'options': ['Director General of Commercial Aviation', 'Directorate General of Civil Aviation', 'Department of General Civil Aviation', 'Directorate General of Commercial Airlines'],
          'correct_index': 1, 'explanation': 'DGCA — Directorate General of Civil Aviation — is India\'s aviation regulatory body under the Ministry of Civil Aviation.',
        },
        {
          'id': 'reg_q2', 'question': 'The minimum age for a Private Pilot License (PPL) in India is:',
          'options': ['16 years', '17 years', '18 years', '21 years'],
          'correct_index': 1, 'explanation': 'As per DGCA CAR Section 7, the minimum age for issuance of PPL is 17 years.',
        },
        {
          'id': 'reg_q3', 'question': 'CAR stands for:',
          'options': ['Civil Aviation Regulations', 'Civil Aviation Requirements', 'Commercial Airline Rules', 'Central Aviation Registry'],
          'correct_index': 1, 'explanation': 'CAR = Civil Aviation Requirements, published by DGCA as regulatory directives.',
        },
        {
          'id': 'reg_q4', 'question': 'ICAO Annex 2 deals with:',
          'options': ['Aerodromes', 'Rules of the Air', 'Meteorology', 'Personnel Licensing'],
          'correct_index': 1, 'explanation': 'ICAO Annex 2 covers Rules of the Air. Annex 1 = Personnel Licensing, Annex 3 = Meteorology, Annex 14 = Aerodromes.',
        },
        {
          'id': 'reg_q5', 'question': 'VFR flight requires a minimum visibility of:',
          'options': ['1.5 km', '3 km', '5 km', '8 km'],
          'correct_index': 2, 'explanation': 'For VFR flight below FL100, ICAO requires minimum 5 km visibility (may vary by airspace class).',
        },
      ],
      'sub_nav': [
        {
          'id': 'nav_q1', 'question': '1 nautical mile equals:',
          'options': ['1.609 km', '1.852 km', '2.000 km', '1.500 km'],
          'correct_index': 1, 'explanation': '1 nautical mile = 1.852 km = 1 minute of latitude along any meridian.',
        },
        {
          'id': 'nav_q2', 'question': 'The magnetic variation is the angle between:',
          'options': ['Track and heading', 'True North and Magnetic North', 'Heading and wind', 'Drift and track'],
          'correct_index': 1, 'explanation': 'Magnetic variation (declination) is the angle between True North and Magnetic North at a given location.',
        },
        {
          'id': 'nav_q3', 'question': 'An isogonal line connects points of equal:',
          'options': ['Temperature', 'Pressure', 'Magnetic variation', 'Elevation'],
          'correct_index': 2, 'explanation': 'Isogonal = equal magnetic variation. Isotherm = temperature. Isobar = pressure. Contour = elevation.',
        },
        {
          'id': 'nav_q4', 'question': 'Dead reckoning navigation uses:',
          'options': ['GPS satellites', 'Known position + heading + speed + time', 'VOR/DME signals', 'Radar vectors'],
          'correct_index': 1, 'explanation': 'Dead reckoning (DR) uses the last known position, heading, airspeed, wind, and elapsed time to estimate current position.',
        },
        {
          'id': 'nav_q5', 'question': 'A VOR provides:',
          'options': ['Distance information', 'Bearing information from the station', 'Altitude information', 'Speed information'],
          'correct_index': 1, 'explanation': 'VOR (VHF Omnidirectional Range) provides magnetic bearing (radial) from the station. DME provides distance.',
        },
      ],
    };
    return List<Map<String, dynamic>>.from(questions[id] ?? questions['sub_met']!);
  }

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
