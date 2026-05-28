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
      };
}
