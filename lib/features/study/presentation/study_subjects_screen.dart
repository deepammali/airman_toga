import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/study_subject.dart';
import '../providers/study_provider.dart';

class StudySubjectsScreen extends ConsumerWidget {
  const StudySubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredSubjectsProvider);
    final filter = ref.watch(subjectFilterProvider);
    final search = ref.watch(subjectSearchProvider);
    final appColors = AppColors.of(context);

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        title: const Text('Study Subjects'),
      ),
      body: Column(
        children: [
          // Search + Filter
          _SearchAndFilter(filter: filter, search: search),

          // Content
          Expanded(
            child: filtered.when(
              loading: () => _buildSkeletons(appColors),
              error: (e, _) => ErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(studySubjectsProvider),
              ),
              data: (subjects) {
                if (subjects.isEmpty) {
                  return EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'No subjects found',
                    subtitle: 'Try clearing the filter or search term.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: subjects.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _SubjectCard(
                    subject: subjects[i],
                    index: i,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletons(AppColors appColors) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => Container(
        height: 100,
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: appColors.border),
        ),
      ).animate(onPlay: (c) => c.repeat()).shimmer(
            duration: 1200.ms,
            color: appColors.shimmer.withValues(alpha: 0.6),
          ),
    );
  }
}

class _SearchAndFilter extends ConsumerWidget {
  final SubjectStatus? filter;
  final String search;

  const _SearchAndFilter({required this.filter, required this.search});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appColors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      color: appColors.background,
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: (v) => ref.read(subjectSearchProvider.notifier).state = v,
            style: TextStyle(color: appColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search subjects...',
              prefixIcon: Icon(Icons.search_rounded, color: appColors.textMuted, size: 20),
              suffixIcon: search.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close_rounded, color: appColors.textMuted, size: 18),
                      onPressed: () => ref.read(subjectSearchProvider.notifier).state = '',
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: filter == null,
                  onTap: () => ref.read(subjectFilterProvider.notifier).state = null,
                ),
                const SizedBox(width: 8),
                ...SubjectStatus.values.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChip(
                      label: s.label,
                      isSelected: filter == s,
                      onTap: () => ref.read(subjectFilterProvider.notifier).state = s,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primary.withValues(alpha: 0.15) : appColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? primary : appColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? primary : appColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SubjectCard extends ConsumerWidget {
  final StudySubject subject;
  final int index;

  const _SubjectCard({required this.subject, required this.index});

  Color _parseColor(String? hex) {
    if (hex == null) return AppTheme.accentBlue;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.accentBlue;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _parseColor(subject.colorHex);
    final appColors = AppColors.of(context);
    final localQuizScore = ref.watch(quizScoreProvider(subject.id));
    final displayScore = localQuizScore ?? subject.quizScore;

    return GestureDetector(
      onTap: () => context.push('/study/${subject.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: appColors.border),
          boxShadow: [
            BoxShadow(color: appColors.shadow, blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Icon(_getIcon(subject.icon), size: 20, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.subject,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: appColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${subject.lessonsCompleted}/${subject.totalLessons} lessons',
                        style: TextStyle(fontSize: 12, color: appColors.textMuted),
                      ),
                    ],
                  ),
                ),
                StatusBadge.fromSubjectStatus(subject.status),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LinearPercentIndicator(
                    lineHeight: 5,
                    percent: subject.progress / 100,
                    backgroundColor: appColors.border,
                    progressColor: color,
                    barRadius: const Radius.circular(4),
                    padding: EdgeInsets.zero,
                    animation: true,
                    animationDuration: 600 + (index * 100),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${subject.progress}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.quiz_outlined, size: 12, color: appColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  '$displayScore',
                  style: TextStyle(fontSize: 12, color: appColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: 50 * index), duration: 400.ms)
          .slideX(begin: 0.05, end: 0, delay: Duration(milliseconds: 50 * index)),
    );
  }

  IconData _getIcon(String? name) {
    switch (name) {
      case 'gavel': return Icons.gavel_rounded;
      case 'cloud': return Icons.cloud_rounded;
      case 'explore': return Icons.explore_rounded;
      case 'settings': return Icons.settings_rounded;
      case 'build': return Icons.build_rounded;
      case 'flight': return Icons.flight_rounded;
      case 'radio': return Icons.radio_rounded;
      default: return Icons.menu_book_rounded;
    }
  }
}
