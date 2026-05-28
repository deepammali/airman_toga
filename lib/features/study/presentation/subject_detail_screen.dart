import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/study_subject.dart';
import '../providers/study_provider.dart';

class SubjectDetailScreen extends ConsumerWidget {
  final String subjectId;

  const SubjectDetailScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectAsync = ref.watch(subjectDetailProvider(subjectId));
    final chapterCompletion = ref.watch(chapterCompletionProvider(subjectId));
    final localQuizScore = ref.watch(quizScoreProvider(subjectId));
    final appColors = AppColors.of(context);

    return Scaffold(
      backgroundColor: appColors.background,
      body: subjectAsync.when(
        loading: () => const LoadingState(message: 'Loading subject...'),
        error: (e, _) => Scaffold(
          appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
          body: ErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(subjectDetailProvider(subjectId)),
          ),
        ),
        data: (subject) {
          // Initialize chapter completion map
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (chapterCompletion.isEmpty && subject.chapters.isNotEmpty) {
              ref.read(chapterCompletionProvider(subjectId).notifier).init(subject.chapters);
            }
          });
          return _SubjectDetailContent(
            subject: subject,
            chapterCompletion: chapterCompletion,
            subjectId: subjectId,
            localQuizScore: localQuizScore,
          );
        },
      ),
    );
  }
}

class _SubjectDetailContent extends ConsumerWidget {
  final StudySubject subject;
  final Map<String, bool> chapterCompletion;
  final String subjectId;
  final int? localQuizScore;

  const _SubjectDetailContent({
    required this.subject,
    required this.chapterCompletion,
    required this.subjectId,
    required this.localQuizScore,
  });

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

    // Calculate dynamic stats from chapter completion map
    final totalChapters = subject.chapters.isNotEmpty ? subject.chapters.length : subject.totalLessons;
    final completedChapters = subject.chapters.isNotEmpty
        ? subject.chapters.where((c) => chapterCompletion[c.id] ?? c.completed).length
        : subject.lessonsCompleted;
    final dynamicProgress = subject.chapters.isNotEmpty
        ? (totalChapters > 0 ? ((completedChapters / totalChapters) * 100).round() : 0)
        : subject.progress;
    final dynamicStatus = statusFromProgress(dynamicProgress);

    return CustomScrollView(
      slivers: [
        // Collapsible App Bar
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: appColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.pop(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.15), appColors.background],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    StatusBadge.fromSubjectStatus(dynamicStatus),
                    const SizedBox(height: 8),
                    Text(
                      subject.subject,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: appColors.textPrimary,
                      ),
                    ),
                    if (subject.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subject.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: appColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats Row
                _buildStatsRow(context, color, completedChapters, totalChapters, dynamicProgress, localQuizScore ?? subject.quizScore),
                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(context),
                const SizedBox(height: 24),

                // AIRMAN AI Placeholder
                _buildAICard(context),
                const SizedBox(height: 24),

                // Chapters
                _buildChaptersSection(context, ref),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    Color color,
    int completed,
    int total,
    int progress,
    int quizScore,
  ) {
    final appColors = AppColors.of(context);

    return Row(
      children: [
        Expanded(
          child: _statCard(
            context,
            '$progress%',
            'Progress',
            CircularPercentIndicator(
              radius: 24,
              lineWidth: 4,
              percent: progress / 100,
              progressColor: color,
              backgroundColor: appColors.border,
              animation: true,
              circularStrokeCap: CircularStrokeCap.round,
              center: Text(
                '$progress%',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: appColors.textPrimary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            context,
            '$completed/$total',
            'Lessons',
            const Icon(Icons.check_circle_outline_rounded, color: AppTheme.accentGreen, size: 32),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            context,
            '$quizScore',
            'Quiz Score',
            const Icon(Icons.emoji_events_outlined, color: AppTheme.gold, size: 32),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _statCard(BuildContext context, String value, String label, Widget icon) {
    final appColors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: appColors.border),
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: appColors.textPrimary),
          ),
          Text(label, style: TextStyle(fontSize: 10, color: appColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final appColors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Practice & Review',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.quiz_rounded,
                label: 'Quiz',
                color: AppTheme.accentBlue,
                onTap: () => context.push(
                  '${AppConstants.routeQuiz.replaceFirst(':subjectId', subject.id)}?name=${Uri.encodeComponent(subject.subject)}',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionButton(
                icon: Icons.style_rounded,
                label: 'Flashcards',
                color: AppTheme.accentOrange,
                onTap: () => context.push(
                  '${AppConstants.routeFlashcards.replaceFirst(':subjectId', subject.id)}?name=${Uri.encodeComponent(subject.subject)}',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionButton(
                icon: Icons.assignment_rounded,
                label: 'Practice\nTest',
                color: AppTheme.accentGreen,
                onTap: () => _showCta(context, 'Practice test coming soon!'),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms);
  }

  void _showCta(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Widget _buildAICard(BuildContext context) {
    final appColors = AppColors.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: appColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome, color: primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text('AIRMAN AI', style: TextStyle(color: appColors.textPrimary, fontSize: 16)),
            ],
          ),
          content: Text(
            'AIRMAN AI will help you clarify aviation concepts here. This feature is coming soon in the next release.',
            style: TextStyle(color: appColors.textSecondary, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Got it', style: TextStyle(color: primary)),
            ),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primary.withValues(alpha: 0.08), appColors.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome, color: primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask AIRMAN AI',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appColors.textPrimary),
                  ),
                  Text(
                    'Clarify aviation concepts with AI assistance',
                    style: TextStyle(fontSize: 11, color: appColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: appColors.textMuted),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildChaptersSection(BuildContext context, WidgetRef ref) {
    if (subject.chapters.isEmpty) {
      return const SizedBox.shrink();
    }

    final appColors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Chapters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: appColors.textPrimary),
            ),
            const Spacer(),
            Text(
              '${subject.chapters.where((c) => chapterCompletion[c.id] ?? c.completed).length}/${subject.chapters.length} done',
              style: TextStyle(fontSize: 12, color: appColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...subject.chapters.asMap().entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ChapterTile(
              chapter: entry.value,
              isCompleted: chapterCompletion[entry.value.id] ?? entry.value.completed,
              onToggle: () => ref.read(chapterCompletionProvider(subjectId).notifier).toggle(entry.value.id),
              onTap: () => context.push(
                AppConstants.routeChapter.replaceFirst(':subjectId', subjectId),
                extra: entry.value,
              ),
              index: entry.key,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final Chapter chapter;
  final bool isCompleted;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final int index;

  const _ChapterTile({
    required this.chapter,
    required this.isCompleted,
    required this.onToggle,
    required this.onTap,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isCompleted ? AppTheme.accentGreen.withValues(alpha: 0.06) : appColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted ? AppTheme.accentGreen.withValues(alpha: 0.3) : appColors.border,
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isCompleted ? AppTheme.accentGreen : appColors.border,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check_rounded : null,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                chapter.chapter,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isCompleted ? appColors.textSecondary : appColors.textPrimary,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor: appColors.textMuted,
                ),
              ),
            ),
            if (chapter.durationMins != null)
              Text(
                '${chapter.durationMins} min',
                style: TextStyle(fontSize: 11, color: appColors.textMuted),
              ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 50 * index + 300), duration: 300.ms)
        .slideX(begin: 0.05, end: 0, delay: Duration(milliseconds: 50 * index + 300));
  }
}
