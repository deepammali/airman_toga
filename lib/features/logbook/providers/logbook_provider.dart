import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/logbook_service.dart';
import '../models/logbook_entry.dart';

final logbookServiceProvider = Provider<LogbookService>((ref) => LogbookService());

final logbookProvider = FutureProvider.autoDispose<LogbookSummary>((ref) async {
  final service = ref.watch(logbookServiceProvider);
  final resp = await service.getSummary();
  if (resp.hasData) return resp.data!;
  throw Exception(resp.error ?? 'Unknown error');
});
