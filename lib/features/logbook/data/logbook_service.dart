import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/api_response.dart';
import '../../../core/storage/hive_service.dart';
import '../models/logbook_entry.dart';

/// Service for managing logbook entries with encrypted local persistence
class LogbookService {
  final _box = HiveService.logbookBox;
  final _uuid = const Uuid();

  Future<ApiResponse<LogbookSummary>> getSummary() async {
    try {
      // Seed initial mock data if empty (for demo purposes)
      if (_box.isEmpty) {
        await _seedMockData();
      }

      final entries = _box.values.map((e) => LogbookEntry.fromJson(Map<String, dynamic>.from(e))).toList();
      
      // Sort by date descending
      entries.sort((a, b) => b.date.compareTo(a.date));

      double total = 0;
      double solo = 0;
      double dual = 0;

      for (var entry in entries) {
        total += entry.duration;
        if (entry.type == 'solo') {
          solo += entry.duration;
        } else {
          dual += entry.duration;
        }
      }

      final summary = LogbookSummary(
        totalHours: total,
        dualHours: dual,
        soloHours: solo,
        nightHours: 2.5, // Mock static field
        instrumentHours: 0.0, // Mock static field
        lastFlight: entries.isNotEmpty ? entries.first.date : 'N/A',
        recencyStatus: 'Current',
        recentEntries: entries.take(10).toList(), // Return latest 10
      );

      return ApiResponse.ok(summary);
    } catch (e) {
      return ApiResponse.err('Failed to load logbook from secure storage.');
    }
  }

  Future<ApiResponse<bool>> addEntry(Map<String, dynamic> data) async {
    try {
      // Simulate network sync delay
      await Future.delayed(Duration(milliseconds: AppConstants.syncDelayMs));

      final entry = LogbookEntry(
        id: 'log_${_uuid.v4()}',
        date: data['date'] ?? DateTime.now().toIso8601String().split('T')[0],
        aircraft: data['aircraft'] ?? 'C172',
        registration: data['registration'],
        route: data['route'] ?? 'Unknown',
        duration: (data['duration'] as num?)?.toDouble() ?? 1.0,
        lesson: data['lesson'] ?? 'General Flight',
        type: data['type'] ?? 'dual',
        remarks: data['remarks'],
      );

      await _box.put(entry.id, entry.toJson());
      return ApiResponse.ok(true);
    } catch (e) {
      return ApiResponse.err('Failed to save flight entry securely.');
    }
  }

  Future<void> _seedMockData() async {
    final mockEntries = [
      {
        'id': 'log_seed_1',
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
        'id': 'log_seed_2',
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
        'id': 'log_seed_3',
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
        'id': 'log_seed_4',
        'date': '2026-04-28',
        'aircraft': 'C172',
        'registration': 'VT-AMA',
        'route': 'VOMM - VOMM',
        'duration': 1.0,
        'lesson': 'Circuit Training',
        'type': 'dual',
        'remarks': 'Landing technique improving.',
      },
    ];

    for (var entry in mockEntries) {
      await _box.put(entry['id'], entry);
    }
  }
}
