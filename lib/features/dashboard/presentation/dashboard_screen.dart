import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/notifications/providers/notifications_provider.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';

import '../models/dashboard_data.dart';
import '../providers/dashboard_provider.dart';
import 'weather_card.dart';
import 'stat_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final appColors = AppColors.of(context);

    return Scaffold(
      backgroundColor: appColors.background,
      body: SafeArea(
        child: dashboardAsync.when(
          loading: () => const LoadingState(message: 'Loading dashboard...'),
          error: (e, _) => ErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (data) => _DashboardContent(data: data, unreadCount: unreadCount),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF1A2235),
        shape: const CircleBorder(),
        child: const Icon(Icons.flight, color: Colors.white, size: 24),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardData data;
  final int unreadCount;

  const _DashboardContent({required this.data, required this.unreadCount});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);
    final firstName = data.cadetName.split(' ').first;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 8),

        // Top bar: TOGA + notification bell
        Row(
          children: [
            Text(
              'TOGA',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: appColors.textPrimary,
                letterSpacing: 2,
              ),
            ),
            const Spacer(),
            _NotificationBell(unreadCount: unreadCount),
          ],
        ).animate().fadeIn(duration: 400.ms),
        const SizedBox(height: 4),

        // Welcome greeting
        Text(
          '$_greeting, $firstName',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: appColors.textPrimary,
          ),
        ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
        const SizedBox(height: 20),

        // Weather Card Carousel
        if (data.weather != null) ...[
          DashboardCarousel(data: data),
          const SizedBox(height: 20),
        ],

        // Stats Grid
        _buildStatsGrid(context, appColors)
            .animate().fadeIn(delay: 200.ms, duration: 400.ms),
        const SizedBox(height: 28),

        // On Your Learning Path
        Text(
          'On Your Learning Path',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: appColors.textPrimary,
          ),
        ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
        const SizedBox(height: 14),
        _buildLearningPathCard(context, appColors)
            .animate().fadeIn(delay: 350.ms, duration: 400.ms),

        // Quick Actions
        const SizedBox(height: 24),
        _buildQuickActions(context, appColors)
            .animate().fadeIn(delay: 400.ms, duration: 400.ms),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context, AppColors appColors) {
    return Column(
      children: [
        // Row 1: Active/Upcoming | Study Streak | Progress
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.people_rounded,
                iconColor: AppTheme.accentBlue,
                value: '${data.activeUpcoming}',
                label: 'Active / Upcoming',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                icon: Icons.local_fire_department_rounded,
                iconColor: AppTheme.accentOrange,
                value: '${data.studyStreak} Days',
                label: 'Study Streak',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                icon: Icons.show_chart_rounded,
                iconColor: const Color(0xFF8B5CF6),
                value: '${data.overallStudyProgress}%',
                label: 'Progress',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Row 2: Advisory | Information | Weather + Focus
        Row(
          children: [
            Expanded(
              child: _buildBadgeTile(
                appColors,
                value: '${data.advisoryCount}',
                label: 'Advisory',
                color: AppTheme.accentBlue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildBadgeTile(
                appColors,
                value: '${data.informationCount}',
                label: 'Information',
                color: AppTheme.accentGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  _buildSmallTile(
                    appColors,
                    icon: Icons.wb_sunny_rounded,
                    iconColor: AppTheme.accentOrange,
                    value: data.weather != null ? '${data.weather!.temperature}°C' : '--',
                    label: data.weather?.airportCode ?? 'METAR',
                  ),
                  const SizedBox(height: 10),
                  _buildSmallTile(
                    appColors,
                    icon: Icons.access_time_rounded,
                    iconColor: const Color(0xFF6366F1),
                    value: '${data.focusTimeMins}m',
                    label: 'Focus Time',
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadgeTile(
    AppColors appColors, {
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: appColors.textMuted),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallTile(
    AppColors appColors, {
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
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
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: appColors.textPrimary),
                ),
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: appColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningPathCard(BuildContext context, AppColors appColors) {
    return GestureDetector(
      onTap: () => context.go(AppConstants.routeStudy),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: appColors.border),
          boxShadow: [
            BoxShadow(color: appColors.shadow, blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 28,
              lineWidth: 5,
              percent: data.overallStudyProgress / 100,
              progressColor: Theme.of(context).colorScheme.primary,
              backgroundColor: appColors.border,
              animation: true,
              circularStrokeCap: CircularStrokeCap.round,
              center: Text(
                '${data.overallStudyProgress}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: appColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your study progress',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: appColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${data.trainingStage} • ${data.course}',
                    style: TextStyle(fontSize: 12, color: appColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: appColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, AppColors appColors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: appColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _quickActionTile(
                context, appColors,
                icon: Icons.menu_book_rounded,
                label: 'Study',
                color: AppTheme.accentBlue,
                onTap: () => context.go(AppConstants.routeStudy),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickActionTile(
                context, appColors,
                icon: Icons.edit_note_rounded,
                label: 'Notes',
                color: AppTheme.accentOrange,
                onTap: () => context.push(AppConstants.routeNotes),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickActionTile(
                context, appColors,
                icon: Icons.flight_outlined,
                label: 'Logbook',
                color: AppTheme.accentGreen,
                onTap: () => context.push(AppConstants.routeLogbook),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickActionTile(
    BuildContext context,
    AppColors appColors, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  final int unreadCount;

  const _NotificationBell({required this.unreadCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appColors = AppColors.of(context);

    return GestureDetector(
      onTap: () => context.push(AppConstants.routeNotifications),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          children: [
            Center(
              child: Icon(Icons.notifications_outlined, size: 26, color: appColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardCarousel extends StatefulWidget {
  final DashboardData data;

  const DashboardCarousel({super.key, required this.data});

  @override
  State<DashboardCarousel> createState() => _DashboardCarouselState();
}

class _DashboardCarouselState extends State<DashboardCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.weather == null) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              WeatherCard(weather: widget.data.weather!),
              _buildFlightRecencyCard(context),
              _buildStudyInsightsCard(context),
              _buildAdvisoriesCard(context),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            4,
            (index) => Container(
              width: _currentPage == index ? 8 : 6,
              height: _currentPage == index ? 8 : 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? Theme.of(context).colorScheme.primary
                    : AppColors.of(context).textMuted.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFlightRecencyCard(BuildContext context) {
    final stats = widget.data.logbook;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3C72).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FLIGHT RECENCY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Logbook Summary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Icon(Icons.flight_takeoff_rounded, size: 32, color: Colors.white.withValues(alpha: 0.8)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${stats.totalHours}',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'HRS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'LAST FLIGHT',
                    style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.6), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stats.lastFlight,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _cardDetailItem('Dual Received', '${stats.dualHours}h'),
                _cardDivider(),
                _cardDetailItem('Solo Flight', '${stats.soloHours}h'),
                _cardDivider(),
                _cardDetailItem('Status', 'PIC Ready'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyInsightsCard(BuildContext context) {
    final progress = widget.data.overallStudyProgress;
    final streak = widget.data.studyStreak;
    final focus = widget.data.focusTimeMins;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6B11FF), Color(0xFF884DFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B11FF).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAILY INSIGHTS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Syllabus & Focus',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Icon(Icons.local_fire_department_rounded, size: 32, color: Colors.white.withValues(alpha: 0.8)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$streak',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'DAYS STREAK',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'FOCUS TODAY',
                    style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.6), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${focus}m',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _cardDetailItem('Progress', '$progress%'),
                _cardDivider(),
                _cardDetailItem('Daily Goal', '45m target'),
                _cardDivider(),
                _cardDetailItem('Streak Status', streak > 0 ? 'Active!' : 'Inactive'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisoriesCard(BuildContext context) {
    final advisories = widget.data.advisoryCount;
    final notices = widget.data.informationCount;
    final active = widget.data.activeUpcoming;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE65C00), Color(0xFFF9D423)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE65C00).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FLIGHT DISPATCH',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Alerts & Briefings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Icon(Icons.warning_amber_rounded, size: 32, color: Colors.white.withValues(alpha: 0.8)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$advisories',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'ADVISORIES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'ACTIVE BRIEFINGS',
                    style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.6), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$active Schedules',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _cardDetailItem('Notices (NOTAM)', '$notices Active'),
                _cardDivider(),
                _cardDetailItem('Status', 'Briefed'),
                _cardDivider(),
                _cardDetailItem('Airspace', 'VOMM Normal'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.6)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }

  Widget _cardDivider() {
    return Container(
      width: 1,
      height: 24,
      color: Colors.white.withValues(alpha: 0.2),
    );
  }
}
