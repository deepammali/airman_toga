import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_service.dart';
import '../models/dashboard_data.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) => DashboardService());

final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  final service = ref.watch(dashboardServiceProvider);
  final resp = await service.getDashboard();
  if (resp.hasData) return resp.data!;
  throw Exception(resp.error ?? 'Unknown error');
});
