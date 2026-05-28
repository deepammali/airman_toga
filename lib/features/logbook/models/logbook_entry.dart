class LogbookEntry {
  final String id;
  final String date;
  final String aircraft;
  final String? registration;
  final String route;
  final double duration;
  final String lesson;
  final String type; // 'dual' | 'solo'
  final String? remarks;

  const LogbookEntry({
    required this.id,
    required this.date,
    required this.aircraft,
    this.registration,
    required this.route,
    required this.duration,
    required this.lesson,
    required this.type,
    this.remarks,
  });

  factory LogbookEntry.fromJson(Map<String, dynamic> json) => LogbookEntry(
        id: json['id'] as String,
        date: json['date'] as String,
        aircraft: json['aircraft'] as String,
        registration: json['registration'] as String?,
        route: json['route'] as String,
        duration: (json['duration'] as num).toDouble(),
        lesson: json['lesson'] as String,
        type: json['type'] as String,
        remarks: json['remarks'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'aircraft': aircraft,
        'registration': registration,
        'route': route,
        'duration': duration,
        'lesson': lesson,
        'type': type,
        'remarks': remarks,
      };
}

class LogbookSummary {
  final double totalHours;
  final double dualHours;
  final double soloHours;
  final double nightHours;
  final double instrumentHours;
  final String lastFlight;
  final String recencyStatus;
  final List<LogbookEntry> recentEntries;

  const LogbookSummary({
    required this.totalHours,
    required this.dualHours,
    required this.soloHours,
    required this.nightHours,
    required this.instrumentHours,
    required this.lastFlight,
    required this.recencyStatus,
    required this.recentEntries,
  });

  factory LogbookSummary.fromJson(Map<String, dynamic> json) => LogbookSummary(
        totalHours: (json['total_hours'] as num).toDouble(),
        dualHours: (json['dual_hours'] as num).toDouble(),
        soloHours: (json['solo_hours'] as num).toDouble(),
        nightHours: (json['night_hours'] as num? ?? 0).toDouble(),
        instrumentHours: (json['instrument_hours'] as num? ?? 0).toDouble(),
        lastFlight: json['last_flight'] as String,
        recencyStatus: json['recency_status'] as String? ?? 'Unknown',
        recentEntries: (json['recent_entries'] as List<dynamic>)
            .map((e) => LogbookEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'total_hours': totalHours,
        'dual_hours': dualHours,
        'solo_hours': soloHours,
        'night_hours': nightHours,
        'instrument_hours': instrumentHours,
        'last_flight': lastFlight,
        'recency_status': recencyStatus,
        'recent_entries': recentEntries.map((e) => e.toJson()).toList(),
      };
}
