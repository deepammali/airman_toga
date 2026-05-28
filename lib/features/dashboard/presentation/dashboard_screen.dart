import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/notifications/providers/notifications_provider.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/dashboard_data.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final authState = ref.watch(authProvider);
    final unreadCount = ref.watch(unreadCountProvider);

    return Scaffold(
      backgroundColor: AppTheme.navyDark,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOGA',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.gold,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              authState.profile?.trainingStage ?? 'Dashboard',
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary),
                onPressed: () => context.push(AppConstants.routeNotifications),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppTheme.accentRed,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$unreadCount',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppTheme.textMuted),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go(AppConstants.routeLogin);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const LoadingState(message: 'Loading your dashboard...'),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (dashboard) => RefreshIndicator(
          color: AppTheme.gold,
          backgroundColor: AppTheme.navyCard,
          onRefresh: () async => ref.invalidate(dashboardProvider),
          child: _DashboardContent(dashboard: dashboard),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardData dashboard;

  const _DashboardContent({required this.dashboard});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Greeting header
        _buildGreeting(dashboard).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),

        const SizedBox(height: 20),

        // Overall Progress Ring
        _buildProgressRing(dashboard)
            .animate()
            .fadeIn(delay: 100.ms, duration: 400.ms)
            .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),

        const SizedBox(height: 16),

        // Upcoming Flight Card
        if (dashboard.upcomingFlight != null) ...[
          _buildUpcomingFlight(dashboard.upcomingFlight!)
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideX(begin: -0.05, end: 0),
          const SizedBox(height: 16),
        ],

        // Info Cards Row
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon: Icons.business_rounded,
                label: 'FTO',
                value: dashboard.assignedFto,
                color: AppTheme.accentBlue,
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                icon: Icons.person_rounded,
                label: 'Instructor',
                value: dashboard.assignedInstructor,
                color: AppTheme.accentOrange,
              ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Logbook Summary Card
        _buildLogbookCard(dashboard)
            .animate()
            .fadeIn(delay: 400.ms, duration: 400.ms)
            .slideX(begin: 0.05, end: 0),

        const SizedBox(height: 16),

        // Continue Study CTA
        _buildContinueStudyCta(context)
            .animate()
            .fadeIn(delay: 500.ms, duration: 400.ms)
            .slideY(begin: 0.1, end: 0),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildGreeting(DashboardData dashboard) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good morning,',
          style: const TextStyle(fontSize: 14, color: AppTheme.textMuted),
        ),
        Text(
          dashboard.cadetName,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.gold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.gold.withOpacity(0.3)),
              ),
              child: Text(
                dashboard.course,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.gold),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.navyCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.navyBorder),
              ),
              child: Text(
                dashboard.trainingStage,
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressRing(DashboardData dashboard) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.navyCard,
            AppTheme.navyMid,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.navyBorder),
      ),
      child: Row(
        children: [
          CircularPercentIndicator(
            radius: 48,
            lineWidth: 6,
            percent: dashboard.overallStudyProgress / 100,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${dashboard.overallStudyProgress}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Text(
                  'done',
                  style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
                ),
              ],
            ),
            progressColor: AppTheme.gold,
            backgroundColor: AppTheme.navyBorder,
            animation: true,
            animationDuration: 1000,
            circularStrokeCap: CircularStrokeCap.round,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall Study Progress',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Keep going — you\'re ${100 - dashboard.overallStudyProgress}% away from completion!',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                _miniStat('Subjects', '7 total'),
                const SizedBox(height: 4),
                _miniStat('Hours logged', '${dashboard.logbook.totalHours}h'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Row(
      children: [
        Text('$label: ', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildUpcomingFlight(UpcomingFlight flight) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentBlue.withOpacity(0.12),
            AppTheme.navyCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flight_takeoff_rounded, size: 16, color: AppTheme.accentBlue),
              const SizedBox(width: 8),
              const Text(
                'Upcoming Flight',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.accentBlue),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Confirmed',
                  style: TextStyle(fontSize: 10, color: AppTheme.accentGreen, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            flight.lesson,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _flightInfoChip(Icons.airplanemode_active_rounded, flight.aircraft),
              const SizedBox(width: 8),
              _flightInfoChip(Icons.calendar_today_outlined, flight.date),
              const SizedBox(width: 8),
              _flightInfoChip(Icons.access_time_rounded, flight.time),
            ],
          ),
          if (flight.route != null) ...[
            const SizedBox(height: 8),
            _flightInfoChip(Icons.route_rounded, flight.route!),
          ],
        ],
      ),
    );
  }

  Widget _flightInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.textMuted),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.navyCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.navyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLogbookCard(DashboardData dashboard) {
    final lb = dashboard.logbook;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.navyCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.navyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, size: 16, color: AppTheme.gold),
              const SizedBox(width: 8),
              const Text(
                'Logbook Summary',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _logbookStat('${lb.totalHours}h', 'Total'),
              _logbookDivider(),
              _logbookStat('${lb.soloHours}h', 'Solo'),
              _logbookDivider(),
              _logbookStat('${lb.dualHours}h', 'Dual'),
              _logbookDivider(),
              _logbookStat(lb.lastFlight, 'Last Flight'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _logbookStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
      ],
    );
  }

  Widget _logbookDivider() {
    return Container(width: 1, height: 32, color: AppTheme.navyBorder);
  }

  Widget _buildContinueStudyCta(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppConstants.routeStudy),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.gold, AppTheme.goldDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.gold.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_stories_rounded, color: AppTheme.navyDark, size: 24),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue Studying',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navyDark,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'View all study subjects and progress',
                    style: TextStyle(fontSize: 12, color: AppTheme.navyMid),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: AppTheme.navyDark),
          ],
        ),
      ),
    );
  }
}
