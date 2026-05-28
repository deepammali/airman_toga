import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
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

    return Scaffold(
      backgroundColor: AppTheme.navyDark,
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

  const _SubjectDetailContent({
    required this.subject,
    required this.chapterCompletion,
    required this.subjectId,
  });

  Color _parseColor(String? hex) {
    if (hex == null) return AppTheme.gold;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.gold;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _parseColor(subject.colorHex);

    return CustomScrollView(
      slivers: [
        // Collapsible App Bar
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: AppTheme.navyDark,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.pop(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.15), AppTheme.navyDark],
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
                    StatusBadge.fromSubjectStatus(subject.status),
                    const SizedBox(height: 8),
                    Text(
                      subject.subject,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (subject.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subject.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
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
                _buildStatsRow(color),
                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(context),
                const SizedBox(height: 24),

                // AIRMAN AI Placeholder
                _buildAICard(context),
                const SizedBox(height: 24),

                // Chapters
                _buildChaptersSection(ref),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(Color color) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            '${subject.progress}%',
            'Progress',
            CircularPercentIndicator(
              radius: 24,
              lineWidth: 4,
              percent: subject.progress / 100,
              progressColor: color,
              backgroundColor: AppTheme.navyBorder,
              animation: true,
              circularStrokeCap: CircularStrokeCap.round,
              center: Text(
                '${subject.progress}%',
                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            '${subject.lessonsCompleted}/${subject.totalLessons}',
            'Lessons',
            const Icon(Icons.check_circle_outline_rounded, color: AppTheme.accentGreen, size: 32),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            '${subject.quizScore}',
            'Quiz Score',
            const Icon(Icons.emoji_events_outlined, color: AppTheme.gold, size: 32),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _statCard(String value, String label, Widget icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.navyCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.navyBorder),
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
          ),
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Practice & Review',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.quiz_rounded,
                label: 'Quiz',
                color: AppTheme.accentBlue,
                onTap: () => _showCta(context, 'Quiz mode coming soon!'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionButton(
                icon: Icons.style_rounded,
                label: 'Flashcards',
                color: AppTheme.accentOrange,
                onTap: () => _showCta(context, 'Flashcard mode coming soon!'),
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
    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppTheme.navyCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.gold.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome, color: AppTheme.gold, size: 18),
              ),
              const SizedBox(width: 10),
              const Text('AIRMAN AI', style: TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
            ],
          ),
          content: const Text(
            'AIRMAN AI will help you clarify aviation concepts here. This feature is coming soon in the next release.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it', style: TextStyle(color: AppTheme.gold)),
            ),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.gold.withOpacity(0.08), AppTheme.navyCard],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.gold.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.gold.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppTheme.gold, size: 20),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask AIRMAN AI',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                  ),
                  Text(
                    'Clarify aviation concepts with AI assistance',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildChaptersSection(WidgetRef ref) {
    if (subject.chapters.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Chapters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
            ),
            const Spacer(),
            Text(
              '${subject.chapters.where((c) => chapterCompletion[c.id] ?? c.completed).length}/${subject.chapters.length} done',
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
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
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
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
  final int index;

  const _ChapterTile({
    required this.chapter,
    required this.isCompleted,
    required this.onToggle,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isCompleted ? AppTheme.accentGreen.withOpacity(0.06) : AppTheme.navyCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted ? AppTheme.accentGreen.withOpacity(0.3) : AppTheme.navyBorder,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.accentGreen : AppTheme.navyBorder,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted ? Icons.check_rounded : null,
                size: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                chapter.chapter,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isCompleted ? AppTheme.textSecondary : AppTheme.textPrimary,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor: AppTheme.textMuted,
                ),
              ),
            ),
            if (chapter.durationMins != null)
              Text(
                '${chapter.durationMins} min',
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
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
