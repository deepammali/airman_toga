import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_service.dart';
import '../data/streak_service.dart';
import '../models/dashboard_data.dart';
import '../../study/providers/study_provider.dart';
import '../../logbook/data/logbook_service.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) => DashboardService());
final streakServiceProvider = Provider<StreakService>((ref) => StreakService());
final logbookServiceProvider = Provider<LogbookService>((ref) => LogbookService());

final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  ref.keepAlive();
  final dashService = ref.watch(dashboardServiceProvider);
  final streakService = ref.watch(streakServiceProvider);
  final logbookService = ref.watch(logbookServiceProvider);
  
  // Watch future at the top to prevent autoDispose during await
  final subjectsFuture = ref.watch(studySubjectsProvider.future);
  
  // Start network and storage calls in parallel
  final dashboardFuture = dashService.getDashboard();
  final logbookFuture = logbookService.getSummary();
  final realStreakFuture = streakService.updateStreak();

  final resp = await dashboardFuture;
  if (!resp.hasData) {
    throw Exception(resp.error ?? 'Unknown error');
  }

  final realStreak = await realStreakFuture;

  // Dynamically calculate overall progress from study subjects
  int dynamicProgress = resp.data!.overallStudyProgress;
  try {
    final list = await subjectsFuture;
    if (list.isNotEmpty) {
      final total = list.map((s) => s.progress).reduce((a, b) => a + b);
      dynamicProgress = (total / list.length).round();
    }
  } catch (_) {}

  // Fetch real logbook stats
  final logbookResp = await logbookFuture;
  DashboardLogbook? realLogbookStats;
  if (logbookResp.hasData) {
    realLogbookStats = DashboardLogbook(
      totalHours: logbookResp.data!.totalHours,
      soloHours: logbookResp.data!.soloHours,
      dualHours: logbookResp.data!.dualHours,
      lastFlight: logbookResp.data!.lastFlight,
    );
  }

  // Return merged data
  return resp.data!.copyWith(
    studyStreak: realStreak,
    overallStudyProgress: dynamicProgress,
    logbook: realLogbookStats ?? resp.data!.logbook,
  );
});
