class UpcomingFlight {
  final String aircraft;
  final String date;
  final String time;
  final String lesson;
  final String? route;

  const UpcomingFlight({
    required this.aircraft,
    required this.date,
    required this.time,
    required this.lesson,
    this.route,
  });

  factory UpcomingFlight.fromJson(Map<String, dynamic> json) => UpcomingFlight(
        aircraft: json['aircraft'] as String,
        date: json['date'] as String,
        time: json['time'] as String,
        lesson: json['lesson'] as String,
        route: json['route'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'aircraft': aircraft,
        'date': date,
        'time': time,
        'lesson': lesson,
        'route': route,
      };
}

class DashboardLogbook {
  final double totalHours;
  final double soloHours;
  final double dualHours;
  final String lastFlight;

  const DashboardLogbook({
    required this.totalHours,
    required this.soloHours,
    required this.dualHours,
    required this.lastFlight,
  });

  factory DashboardLogbook.fromJson(Map<String, dynamic> json) => DashboardLogbook(
        totalHours: (json['total_hours'] as num).toDouble(),
        soloHours: (json['solo_hours'] as num).toDouble(),
        dualHours: (json['dual_hours'] as num).toDouble(),
        lastFlight: json['last_flight'] as String,
      );

  Map<String, dynamic> toJson() => {
        'total_hours': totalHours,
        'solo_hours': soloHours,
        'dual_hours': dualHours,
        'last_flight': lastFlight,
      };
}

class WeatherData {
  final String airportCode;
  final String location;
  final int temperature;
  final String condition;
  final int pressure;
  final String wind;
  final String visibility;
  final String cloud;
  final String time;
  final String weatherIcon;
  final String metar;
  final String taf;

  const WeatherData({
    required this.airportCode,
    required this.location,
    required this.temperature,
    required this.condition,
    required this.pressure,
    required this.wind,
    required this.visibility,
    required this.cloud,
    required this.time,
    required this.weatherIcon,
    this.metar = 'METAR VOMM 280400Z 18005KT 120V230 4000 HZ SCT020 SCT080 34/23 Q1008 NOSIG=',
    this.taf = 'TAF VOMM 280200Z 2803/2909 18010KT 5000 HZ SCT020 TEMPO 2809/2813 14010G20KT 3000 TSRA SCT015 FEW020CB=',
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) => WeatherData(
        airportCode: json['airport_code'] as String,
        location: json['location'] as String,
        temperature: (json['temperature'] as num).toInt(),
        condition: json['condition'] as String,
        pressure: (json['pressure'] as num).toInt(),
        wind: json['wind'] as String,
        visibility: json['visibility'] as String,
        cloud: json['cloud'] as String,
        time: json['time'] as String,
        weatherIcon: json['weather_icon'] as String? ?? 'partly_cloudy',
        metar: json['metar'] as String? ?? 'METAR VOMM 280400Z 18005KT 120V230 4000 HZ SCT020 SCT080 34/23 Q1008 NOSIG=',
        taf: json['taf'] as String? ?? 'TAF VOMM 280200Z 2803/2909 18010KT 5000 HZ SCT020 TEMPO 2809/2813 14010G20KT 3000 TSRA SCT015 FEW020CB=',
      );

  Map<String, dynamic> toJson() => {
        'airport_code': airportCode,
        'location': location,
        'temperature': temperature,
        'condition': condition,
        'pressure': pressure,
        'wind': wind,
        'visibility': visibility,
        'cloud': cloud,
        'time': time,
        'weather_icon': weatherIcon,
        'metar': metar,
        'taf': taf,
      };
}

class DashboardData {
  final String cadetName;
  final String course;
  final String trainingStage;
  final String assignedFto;
  final String assignedInstructor;
  final int overallStudyProgress;
  final UpcomingFlight? upcomingFlight;
  final DashboardLogbook logbook;
  final int notificationsUnread;
  final WeatherData? weather;
  final int studyStreak;
  final int focusTimeMins;
  final int advisoryCount;
  final int informationCount;
  final int activeUpcoming;

  const DashboardData({
    required this.cadetName,
    required this.course,
    required this.trainingStage,
    required this.assignedFto,
    required this.assignedInstructor,
    required this.overallStudyProgress,
    this.upcomingFlight,
    required this.logbook,
    required this.notificationsUnread,
    this.weather,
    this.studyStreak = 0,
    this.focusTimeMins = 0,
    this.advisoryCount = 0,
    this.informationCount = 0,
    this.activeUpcoming = 0,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        cadetName: json['cadet_name'] as String,
        course: json['course'] as String,
        trainingStage: json['training_stage'] as String,
        assignedFto: json['assigned_fto'] as String,
        assignedInstructor: json['assigned_instructor'] as String,
        overallStudyProgress: (json['overall_study_progress'] as num).toInt().clamp(0, 100),
        upcomingFlight: json['upcoming_flight'] != null
            ? UpcomingFlight.fromJson(json['upcoming_flight'] as Map<String, dynamic>)
            : null,
        logbook: DashboardLogbook.fromJson(json['logbook'] as Map<String, dynamic>),
        notificationsUnread: (json['notifications_unread'] as num? ?? 0).toInt(),
        weather: json['weather'] != null
            ? WeatherData.fromJson(json['weather'] as Map<String, dynamic>)
            : null,
        studyStreak: (json['study_streak'] as num? ?? 0).toInt(),
        focusTimeMins: (json['focus_time_mins'] as num? ?? 0).toInt(),
        advisoryCount: (json['advisory_count'] as num? ?? 0).toInt(),
        informationCount: (json['information_count'] as num? ?? 0).toInt(),
        activeUpcoming: (json['active_upcoming'] as num? ?? 0).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'cadet_name': cadetName,
        'course': course,
        'training_stage': trainingStage,
        'assigned_fto': assignedFto,
        'assigned_instructor': assignedInstructor,
        'overall_study_progress': overallStudyProgress,
        'upcoming_flight': upcomingFlight?.toJson(),
        'logbook': logbook.toJson(),
        'notifications_unread': notificationsUnread,
        'weather': weather?.toJson(),
        'study_streak': studyStreak,
        'focus_time_mins': focusTimeMins,
        'advisory_count': advisoryCount,
        'information_count': informationCount,
        'active_upcoming': activeUpcoming,
      };

  DashboardData copyWith({
    String? cadetName,
    String? course,
    String? trainingStage,
    String? assignedFto,
    String? assignedInstructor,
    int? overallStudyProgress,
    UpcomingFlight? upcomingFlight,
    DashboardLogbook? logbook,
    int? notificationsUnread,
    WeatherData? weather,
    int? studyStreak,
    int? focusTimeMins,
    int? advisoryCount,
    int? informationCount,
    int? activeUpcoming,
  }) {
    return DashboardData(
      cadetName: cadetName ?? this.cadetName,
      course: course ?? this.course,
      trainingStage: trainingStage ?? this.trainingStage,
      assignedFto: assignedFto ?? this.assignedFto,
      assignedInstructor: assignedInstructor ?? this.assignedInstructor,
      overallStudyProgress: overallStudyProgress ?? this.overallStudyProgress,
      upcomingFlight: upcomingFlight ?? this.upcomingFlight,
      logbook: logbook ?? this.logbook,
      notificationsUnread: notificationsUnread ?? this.notificationsUnread,
      weather: weather ?? this.weather,
      studyStreak: studyStreak ?? this.studyStreak,
      focusTimeMins: focusTimeMins ?? this.focusTimeMins,
      advisoryCount: advisoryCount ?? this.advisoryCount,
      informationCount: informationCount ?? this.informationCount,
      activeUpcoming: activeUpcoming ?? this.activeUpcoming,
    );
  }
}
