import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../models/quiz_question.dart';
import '../providers/quiz_provider.dart';
import '../providers/study_provider.dart';

/// Full-screen quiz experience: one question at a time, A/B/C/D options,
/// instant feedback with explanation, final results screen.
class QuizScreen extends ConsumerStatefulWidget {
  final String subjectId;
  final String subjectName;

  const QuizScreen({super.key, required this.subjectId, required this.subjectName});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<QuizQuestion>? _questions;
  int _currentIndex = 0;
  int _correctCount = 0;
  int? _selectedOption;
  bool _answered = false;
  final List<int> _wrongIndices = [];
  late Stopwatch _stopwatch;
  bool _quizComplete = false;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
  }

  void _selectOption(int index) {
    if (_answered) return;
    HapticFeedback.lightImpact();
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == _questions![_currentIndex].correctIndex) {
        _correctCount++;
        HapticFeedback.mediumImpact();
      } else {
        _wrongIndices.add(_currentIndex);
        HapticFeedback.heavyImpact();
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions!.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      _stopwatch.stop();
      setState(() => _quizComplete = true);
      final score = _result.percentage.round();
      ref.read(quizScoreProvider(widget.subjectId).notifier).updateScore(score);
    }
  }

  QuizResult get _result => QuizResult(
        totalQuestions: _questions!.length,
        correctAnswers: _correctCount,
        timeTakenSecs: _stopwatch.elapsed.inSeconds,
        wrongIndices: _wrongIndices,
      );

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);
    final quizAsync = ref.watch(quizQuestionsProvider(widget.subjectId));

    return quizAsync.when(
      loading: () => Scaffold(
        backgroundColor: appColors.background,
        appBar: AppBar(backgroundColor: appColors.background, elevation: 0),
        body: const LoadingState(message: 'Loading Quiz...'),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: appColors.background,
        appBar: AppBar(backgroundColor: appColors.background, elevation: 0),
        body: ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(quizQuestionsProvider(widget.subjectId)),
        ),
      ),
      data: (questions) {
        _questions ??= questions;

        if (_quizComplete) {
          return _buildResultsScreen(appColors);
        }

        final question = _questions![_currentIndex];
        return Scaffold(
          backgroundColor: appColors.background,
          appBar: AppBar(
        backgroundColor: appColors.background,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => _showExitConfirmation(context, appColors),
        ),
        title: Text(widget.subjectName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1}/${_questions!.length}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.accentBlue),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions!.length,
                backgroundColor: appColors.border,
                color: AppTheme.accentBlue,
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 24),

            // Question
            Text(
              question.question,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: appColors.textPrimary, height: 1.4),
            ).animate().fadeIn(duration: 300.ms),
            const SizedBox(height: 24),

            // Options
            Expanded(
              child: ListView.separated(
                itemCount: question.options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return _OptionTile(
                    label: String.fromCharCode(65 + index), // A, B, C, D
                    text: question.options[index],
                    isSelected: _selectedOption == index,
                    isCorrect: index == question.correctIndex,
                    showResult: _answered,
                    onTap: () => _selectOption(index),
                  ).animate().fadeIn(delay: Duration(milliseconds: 50 * index), duration: 250.ms);
                },
              ),
            ),

            // Explanation (after answering)
            if (_answered) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentBlue.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: AppTheme.accentBlue, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        question.explanation,
                        style: TextStyle(fontSize: 13, color: appColors.textSecondary, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _currentIndex < _questions!.length - 1 ? 'Next Question →' : 'See Results',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  },
);
  }

  Widget _buildResultsScreen(AppColors appColors) {
    final result = _result;
    final color = result.percentage >= 75 ? AppTheme.accentGreen : (result.percentage >= 60 ? AppTheme.accentOrange : AppTheme.accentRed);

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.background,
        title: const Text('Quiz Results', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Score circle
          Center(
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.1),
                border: Border.all(color: color.withValues(alpha: 0.4), width: 4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${result.percentage.round()}%',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: color),
                  ),
                  Text(result.grade, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                ],
              ),
            ),
          ).animate().scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 400.ms, curve: Curves.elasticOut),
          const SizedBox(height: 28),

          // Stats row
          Row(
            children: [
              _resultStat(appColors, '${result.correctAnswers}', 'Correct', AppTheme.accentGreen),
              const SizedBox(width: 12),
              _resultStat(appColors, '${result.wrongAnswers}', 'Wrong', AppTheme.accentRed),
              const SizedBox(width: 12),
              _resultStat(appColors, _formatTime(result.timeTakenSecs), 'Time', AppTheme.accentBlue),
            ],
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 28),

          // Wrong answers review
          if (result.wrongIndices.isNotEmpty) ...[
            Text(
              'Review Wrong Answers',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: appColors.textPrimary),
            ),
            const SizedBox(height: 12),
            ...result.wrongIndices.map((i) {
              final q = _questions![i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.accentRed.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentRed.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.question, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: appColors.textPrimary)),
                    const SizedBox(height: 6),
                    Text('✓ ${q.options[q.correctIndex]}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.accentGreen)),
                    const SizedBox(height: 4),
                    Text(q.explanation, style: TextStyle(fontSize: 11, color: appColors.textMuted)),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
          ],

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _currentIndex = 0;
                      _correctCount = 0;
                      _selectedOption = null;
                      _answered = false;
                      _wrongIndices.clear();
                      _quizComplete = false;
                      _stopwatch = Stopwatch()..start();
                    });
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accentBlue,
                    side: const BorderSide(color: AppTheme.accentBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Done'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _resultStat(AppColors appColors, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: appColors.border),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: appColors.textMuted)),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}m ${s}s';
  }

  void _showExitConfirmation(BuildContext context, AppColors appColors) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: appColors.surface,
        title: Text('Quit Quiz?', style: TextStyle(color: appColors.textPrimary)),
        content: Text('Your progress will be lost.', style: TextStyle(color: appColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Continue', style: TextStyle(color: appColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.pop();
            },
            child: const Text('Quit', style: TextStyle(color: AppTheme.accentRed)),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);

    Color bgColor = appColors.surface;
    Color borderColor = appColors.border;
    Color labelColor = appColors.textSecondary;

    if (showResult) {
      if (isCorrect) {
        bgColor = AppTheme.accentGreen.withValues(alpha: 0.08);
        borderColor = AppTheme.accentGreen.withValues(alpha: 0.4);
        labelColor = AppTheme.accentGreen;
      } else if (isSelected && !isCorrect) {
        bgColor = AppTheme.accentRed.withValues(alpha: 0.08);
        borderColor = AppTheme.accentRed.withValues(alpha: 0.4);
        labelColor = AppTheme.accentRed;
      }
    } else if (isSelected) {
      bgColor = AppTheme.accentBlue.withValues(alpha: 0.08);
      borderColor = AppTheme.accentBlue.withValues(alpha: 0.4);
      labelColor = AppTheme.accentBlue;
    }

    return GestureDetector(
      onTap: showResult ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: labelColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: showResult
                    ? Icon(
                        isCorrect ? Icons.check_rounded : (isSelected ? Icons.close_rounded : null),
                        size: 16,
                        color: labelColor,
                      )
                    : Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: labelColor)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: appColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
