import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../models/logbook_entry.dart';
import '../providers/logbook_provider.dart';

class LogbookScreen extends ConsumerWidget {
  const LogbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logbookAsync = ref.watch(logbookProvider);
    final appColors = AppColors.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        title: const Text('Logbook'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: logbookAsync.when(
        loading: () => const LoadingState(message: 'Loading logbook...'),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(logbookProvider),
        ),
        data: (summary) => RefreshIndicator(
          color: primary,
          backgroundColor: appColors.surface,
          onRefresh: () async => ref.invalidate(logbookProvider),
          child: _LogbookContent(summary: summary),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFlightSheet(context, ref, appColors),
        backgroundColor: primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddFlightSheet(BuildContext context, WidgetRef ref, AppColors appColors) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => _AddFlightSheet(
        appColors: appColors,
        onAdd: (data) async {
          final service = ref.read(logbookServiceProvider);
          final resp = await service.addEntry(data);
          if (resp.hasData && resp.data == true) {
            ref.invalidate(logbookProvider);
          }
        },
      ),
    );
  }
}

class _AddFlightSheet extends StatefulWidget {
  final AppColors appColors;
  final Function(Map<String, dynamic>) onAdd;

  const _AddFlightSheet({required this.appColors, required this.onAdd});

  @override
  State<_AddFlightSheet> createState() => _AddFlightSheetState();
}

class _AddFlightSheetState extends State<_AddFlightSheet> {
  final _aircraftController = TextEditingController(text: 'Cessna 172');
  final _regController = TextEditingController(text: 'VT-AMA');
  final _routeController = TextEditingController(text: 'VOMM - Training Area - VOMM');
  final _durationController = TextEditingController();
  final _lessonController = TextEditingController();
  String _type = 'dual';

  bool _isLoading = false;

  void _submit() async {
    if (_durationController.text.isEmpty || _lessonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'date': DateTime.now().toIso8601String().split('T').first,
      'aircraft': _aircraftController.text,
      'registration': _regController.text,
      'route': _routeController.text,
      'duration': double.tryParse(_durationController.text) ?? 1.0,
      'lesson': _lessonController.text,
      'type': _type,
    };

    await widget.onAdd(data);

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      decoration: BoxDecoration(
        color: widget.appColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Add Flight Entry', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: widget.appColors.textPrimary)),
              IconButton(icon: Icon(Icons.close, color: widget.appColors.textSecondary), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _lessonController,
            decoration: InputDecoration(
              labelText: 'Lesson / Flight Purpose*',
              labelStyle: TextStyle(color: widget.appColors.textMuted),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.appColors.border), borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary), borderRadius: BorderRadius.circular(12)),
            ),
            style: TextStyle(color: widget.appColors.textPrimary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _durationController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Duration (hours)*',
                    labelStyle: TextStyle(color: widget.appColors.textMuted),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.appColors.border), borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary), borderRadius: BorderRadius.circular(12)),
                  ),
                  style: TextStyle(color: widget.appColors.textPrimary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: widget.appColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _type,
                      dropdownColor: widget.appColors.surfaceAlt,
                      isExpanded: true,
                      style: TextStyle(color: widget.appColors.textPrimary, fontSize: 16),
                      items: const [
                        DropdownMenuItem(value: 'dual', child: Text('Dual')),
                        DropdownMenuItem(value: 'solo', child: Text('Solo')),
                      ],
                      onChanged: (val) => setState(() => _type = val!),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _aircraftController,
                  decoration: InputDecoration(
                    labelText: 'Aircraft',
                    labelStyle: TextStyle(color: widget.appColors.textMuted),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.appColors.border), borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary), borderRadius: BorderRadius.circular(12)),
                  ),
                  style: TextStyle(color: widget.appColors.textPrimary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _regController,
                  decoration: InputDecoration(
                    labelText: 'Registration',
                    labelStyle: TextStyle(color: widget.appColors.textMuted),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.appColors.border), borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary), borderRadius: BorderRadius.circular(12)),
                  ),
                  style: TextStyle(color: widget.appColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _routeController,
            decoration: InputDecoration(
              labelText: 'Route',
              labelStyle: TextStyle(color: widget.appColors.textMuted),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.appColors.border), borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary), borderRadius: BorderRadius.circular(12)),
            ),
            style: TextStyle(color: widget.appColors.textPrimary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Save Entry', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogbookContent extends StatelessWidget {
  final LogbookSummary summary;

  const _LogbookContent({required this.summary});

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header stats
        _buildHoursGrid(appColors).animate().fadeIn(duration: 400.ms),
        const SizedBox(height: 20),

        // Recency Status
        _buildRecencyCard(appColors).animate().fadeIn(delay: 100.ms, duration: 400.ms),
        const SizedBox(height: 20),

        // Recent Entries Header
        Row(
          children: [
            Text(
              'Recent Flights',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: appColors.textPrimary),
            ),
            const Spacer(),
            Text(
              '${summary.recentEntries.length} entries',
              style: TextStyle(fontSize: 12, color: appColors.textMuted),
            ),
          ],
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 12),

        // Entries
        if (summary.recentEntries.isEmpty)
          EmptyState(
            icon: Icons.flight_land_rounded,
            title: 'No logbook entries',
            subtitle: 'Your flight entries will appear here.',
          )
        else
          ...summary.recentEntries.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LogbookEntryCard(entry: e.value, index: e.key),
                ),
              ),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildHoursGrid(AppColors appColors) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.0,
      children: [
        _hourCard(appColors, '${summary.totalHours}h', 'Total Hours', AppTheme.gold, Icons.flight),
        _hourCard(appColors, '${summary.soloHours}h', 'Solo Hours', AppTheme.accentGreen, Icons.person_rounded),
        _hourCard(appColors, '${summary.dualHours}h', 'Dual Hours', AppTheme.accentBlue, Icons.people_rounded),
        _hourCard(appColors, summary.lastFlight, 'Last Flight', AppTheme.accentOrange, Icons.event_rounded),
      ],
    );
  }

  Widget _hourCard(AppColors appColors, String value, String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: appColors.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(label, style: TextStyle(fontSize: 10, color: appColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecencyCard(AppColors appColors) {
    final isCurrent = summary.recencyStatus == 'Current';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppTheme.accentGreen.withValues(alpha: 0.08)
            : AppTheme.accentOrange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent ? AppTheme.accentGreen.withValues(alpha: 0.3) : AppTheme.accentOrange.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCurrent ? Icons.verified_rounded : Icons.warning_amber_rounded,
            color: isCurrent ? AppTheme.accentGreen : AppTheme.accentOrange,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recency Status: ${summary.recencyStatus}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isCurrent ? AppTheme.accentGreen : AppTheme.accentOrange,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isCurrent
                      ? 'You meet all recency/currency requirements.'
                      : 'Please check with your instructor.',
                  style: TextStyle(fontSize: 11, color: appColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogbookEntryCard extends StatelessWidget {
  final LogbookEntry entry;
  final int index;

  const _LogbookEntryCard({required this.entry, required this.index});

  @override
  Widget build(BuildContext context) {
    final isSolo = entry.type == 'solo';
    final typeColor = isSolo ? AppTheme.accentGreen : AppTheme.accentBlue;
    final appColors = AppColors.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: typeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  entry.type.toUpperCase(),
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: typeColor, letterSpacing: 1),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                entry.date,
                style: TextStyle(fontSize: 12, color: appColors.textMuted),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${entry.duration}h',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.lesson,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.airplanemode_active_rounded, size: 12, color: appColors.textMuted),
              const SizedBox(width: 4),
              Text(
                '${entry.aircraft}${entry.registration != null ? ' · ${entry.registration}' : ''}',
                style: TextStyle(fontSize: 12, color: appColors.textSecondary),
              ),
              const SizedBox(width: 12),
              Icon(Icons.route_rounded, size: 12, color: appColors.textMuted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  entry.route,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: appColors.textSecondary),
                ),
              ),
            ],
          ),
          if (entry.remarks != null) ...[
            const SizedBox(height: 8),
            Divider(color: appColors.border, height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.comment_outlined, size: 11, color: appColors.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    entry.remarks!,
                    style: TextStyle(fontSize: 11, color: appColors.textMuted, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 100 * index + 300), duration: 350.ms)
        .slideY(begin: 0.05, end: 0, delay: Duration(milliseconds: 100 * index + 300));
  }
}
