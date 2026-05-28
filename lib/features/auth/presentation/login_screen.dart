import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;

  Future<void> _loginAsCadet() async {
    setState(() => _isLoading = true);
    final success = await ref.read(authProvider.notifier).login(
          username: 'arjun_menon',
          password: 'mock_password',
        );
    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        context.go(AppConstants.routeDashboard);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login failed. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);

    return Scaffold(
      backgroundColor: appColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),

              // Logo + Brand
              _buildBrand(appColors)
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: -0.2, end: 0, duration: 600.ms, curve: Curves.easeOut),

              const SizedBox(height: 56),

              // Mock Cadet Card
              _buildCadetCard(appColors)
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 500.ms)
                  .slideY(begin: 0.15, end: 0, duration: 500.ms, curve: Curves.easeOut),

              const SizedBox(height: 32),

              // Login Button
              AppButton(
                label: 'Continue as Cadet',
                icon: Icons.flight_takeoff_rounded,
                onPressed: _isLoading ? null : _loginAsCadet,
                isLoading: _isLoading,
                fullWidth: true,
                height: 54,
              )
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0, duration: 400.ms),

              const SizedBox(height: 16),

              Center(
                child: Text(
                  'Mock cadet profile — for assessment only',
                  style: TextStyle(fontSize: 12, color: appColors.textMuted),
                ),
              )
                  .animate()
                  .fadeIn(delay: 600.ms),

              const SizedBox(height: 48),

              // Footer
              _buildFooter(appColors).animate().fadeIn(delay: 700.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrand(AppColors appColors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AIRMAN Logo Mark
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withValues(alpha: 0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.flight, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 20),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'TOGA',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: appColors.textPrimary,
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'AI-Powered Pilot Learning Platform',
          style: TextStyle(
            fontSize: 15,
            color: appColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppTheme.accentGreen,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'AIRMAN Aeronautics Pvt. Ltd.',
              style: TextStyle(fontSize: 12, color: appColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCadetCard(AppColors appColors) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentBlue.withValues(alpha: 0.8),
                      AppTheme.accentBlue,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    'AM',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arjun Menon',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: appColors.textPrimary,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        'CADET',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: primary,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: appColors.border),
          const SizedBox(height: 16),
          _infoRow(appColors, Icons.school_outlined, 'Course', 'PPL — Private Pilot Licence'),
          const SizedBox(height: 10),
          _infoRow(appColors, Icons.timeline_rounded, 'Stage', 'Navigation Phase'),
          const SizedBox(height: 10),
          _infoRow(appColors, Icons.business_rounded, 'FTO', 'AIRMAN Flight Academy'),
          const SizedBox(height: 10),
          _infoRow(appColors, Icons.person_outline_rounded, 'Instructor', 'Capt. R. Sharma'),
          const SizedBox(height: 10),
          _infoRow(appColors, Icons.location_on_outlined, 'Base', 'Chennai, Tamil Nadu'),
        ],
      ),
    );
  }

  Widget _infoRow(AppColors appColors, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: appColors.textMuted),
        const SizedBox(width: 10),
        Text(
          '$label  ',
          style: TextStyle(fontSize: 12, color: appColors.textMuted),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: appColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(AppColors appColors) {
    return Column(
      children: [
        Divider(color: appColors.border),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, size: 14, color: appColors.textMuted),
            const SizedBox(width: 6),
            Text(
              'Secured by AIRMAN Auth · TOGA v1.0.0',
              style: TextStyle(fontSize: 11, color: appColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
