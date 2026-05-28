import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/theme_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appColors = AppColors.of(context);
    final authState = ref.watch(authProvider);
    final dashboardAsync = ref.watch(dashboardProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    final cadetName = dashboardAsync.valueOrNull?.cadetName ?? authState.profile?.name ?? 'Cadet';
    final course = dashboardAsync.valueOrNull?.course ?? 'PPL';
    final fto = dashboardAsync.valueOrNull?.assignedFto ?? 'AIRMAN Academy';

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile Header
          _buildProfileHeader(context, appColors, cadetName, course, fto)
              .animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 28),

          // Settings Section
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: appColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          _buildSettingsCard(context, ref, appColors, isDark)
              .animate().fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: 24),

          // Quick Links Section
          Text(
            'Quick Links',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: appColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          _buildQuickLinksCard(context, appColors)
              .animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 24),

          // About Section
          _buildAboutCard(context, appColors)
              .animate().fadeIn(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 24),

          // Logout
          _buildLogoutButton(context, ref, appColors)
              .animate().fadeIn(delay: 400.ms, duration: 400.ms),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, AppColors appColors, String name, String course, String fto) {
    final initials = name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.accentBlue.withValues(alpha: 0.8), AppTheme.accentBlue],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: appColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  course,
                  style: TextStyle(fontSize: 13, color: appColors.textSecondary),
                ),
                Text(
                  fto,
                  style: TextStyle(fontSize: 12, color: appColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, WidgetRef ref, AppColors appColors, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: Text('Dark Mode', style: TextStyle(color: appColors.textPrimary, fontSize: 15)),
            subtitle: Text(
              isDark ? 'Aviation dark theme' : 'Light theme',
              style: TextStyle(fontSize: 12, color: appColors.textMuted),
            ),
            secondary: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: isDark ? AppTheme.gold : AppTheme.accentOrange,
            ),
            value: isDark,
            activeThumbColor: AppTheme.gold,
            onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLinksCard(BuildContext context, AppColors appColors) {
    return Container(
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          _settingsTile(
            context, appColors,
            icon: Icons.notifications_outlined,
            iconColor: AppTheme.accentBlue,
            title: 'Notifications',
            onTap: () => context.push(AppConstants.routeNotifications),
          ),
          Divider(color: appColors.border, height: 1),
          _settingsTile(
            context, appColors,
            icon: Icons.flight_outlined,
            iconColor: AppTheme.accentGreen,
            title: 'Logbook',
            onTap: () => context.push(AppConstants.routeLogbook),
          ),
          Divider(color: appColors.border, height: 1),
          _settingsTile(
            context, appColors,
            icon: Icons.edit_note_rounded,
            iconColor: AppTheme.accentOrange,
            title: 'Study Notes',
            onTap: () => context.push(AppConstants.routeNotes),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile(
    BuildContext context,
    AppColors appColors, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      title: Text(title, style: TextStyle(color: appColors.textPrimary, fontSize: 15)),
      trailing: Icon(Icons.chevron_right_rounded, color: appColors.textMuted, size: 20),
      onTap: onTap,
    );
  }

  Widget _buildAboutCard(BuildContext context, AppColors appColors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.flight, size: 22, color: AppTheme.gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOGA v1.0.0',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appColors.textPrimary),
                ),
                Text(
                  'AIRMAN Aeronautics Pvt. Ltd.',
                  style: TextStyle(fontSize: 12, color: appColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref, AppColors appColors) {
    return GestureDetector(
      onTap: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: appColors.surface,
            title: Text('Logout?', style: TextStyle(color: appColors.textPrimary)),
            content: Text(
              'You will need to sign in again.',
              style: TextStyle(color: appColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text('Cancel', style: TextStyle(color: appColors.textMuted)),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Logout', style: TextStyle(color: AppTheme.accentRed)),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await ref.read(authProvider.notifier).logout();
          if (context.mounted) {
            context.go(AppConstants.routeLogin);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.accentRed.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.accentRed.withValues(alpha: 0.2)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, size: 18, color: AppTheme.accentRed),
            SizedBox(width: 8),
            Text(
              'Sign Out',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.accentRed),
            ),
          ],
        ),
      ),
    );
  }
}
