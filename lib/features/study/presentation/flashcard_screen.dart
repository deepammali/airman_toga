import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../models/flashcard.dart';

/// Swipeable flashcard study screen with 3D flip animation.
class FlashcardScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const FlashcardScreen({super.key, required this.subjectId, required this.subjectName});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> with SingleTickerProviderStateMixin {
  late List<Flashcard> _cards;
  int _currentIndex = 0;
  bool _showBack = false;
  int _knewCount = 0;
  bool _complete = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _cards = getFlashcardsForSubject(widget.subjectId);
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    HapticFeedback.lightImpact();
    if (_showBack) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _showBack = !_showBack);
  }

  void _swipe(bool knew) {
    HapticFeedback.mediumImpact();
    if (knew) _knewCount++;

    if (_currentIndex < _cards.length - 1) {
      // Reset flip
      if (_showBack) {
        _flipController.reverse();
      }
      setState(() {
        _currentIndex++;
        _showBack = false;
      });
    } else {
      setState(() => _complete = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);

    if (_complete) {
      return _buildSummary(appColors);
    }

    final card = _cards[_currentIndex];

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.background,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(widget.subjectName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1}/${_cards.length}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.accentOrange),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            // Progress
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _cards.length,
                backgroundColor: appColors.border,
                color: AppTheme.accentOrange,
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap card to flip',
              style: TextStyle(fontSize: 12, color: appColors.textMuted),
            ),
            const SizedBox(height: 16),

            // Flashcard
            Expanded(
              child: GestureDetector(
                onTap: _flipCard,
                onHorizontalDragEnd: (details) {
                  if (!_showBack) return; // Must flip first to see answer
                  if (details.primaryVelocity == null) return;
                  if (details.primaryVelocity! < -200) {
                    _swipe(false); // Swipe left = didn't know
                  } else if (details.primaryVelocity! > 200) {
                    _swipe(true); // Swipe right = knew it
                  }
                },
                child: AnimatedBuilder(
                  animation: _flipAnimation,
                  card: card,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons (visible after flip)
            if (_showBack)
              Row(
                children: [
                  Expanded(
                    child: _SwipeButton(
                      icon: Icons.close_rounded,
                      label: "Didn't Know",
                      color: AppTheme.accentRed,
                      onTap: () => _swipe(false),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _SwipeButton(
                      icon: Icons.check_rounded,
                      label: 'Knew It!',
                      color: AppTheme.accentGreen,
                      onTap: () => _swipe(true),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms)
            else
              const SizedBox(height: 52), // Placeholder for consistent layout

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(AppColors appColors) {
    final total = _cards.length;
    final percentage = total > 0 ? (_knewCount / total * 100).round() : 0;
    final color = percentage >= 75 ? AppTheme.accentGreen : (percentage >= 50 ? AppTheme.accentOrange : AppTheme.accentRed);

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.background,
        title: const Text('Flashcard Results', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.1),
                  border: Border.all(color: color.withValues(alpha: 0.4), width: 4),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$_knewCount/$total', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
                    Text('Knew', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
                  ],
                ),
              ).animate().scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 400.ms, curve: Curves.elasticOut),
              const SizedBox(height: 24),
              Text(
                percentage >= 75 ? 'Great recall! 🎉' : percentage >= 50 ? 'Getting there! 💪' : 'Keep practicing! 📚',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: appColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'You remembered $percentage% of the flashcards',
                style: TextStyle(fontSize: 14, color: appColors.textSecondary),
              ),
              const SizedBox(height: 36),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _currentIndex = 0;
                          _showBack = false;
                          _knewCount = 0;
                          _complete = false;
                          if (_flipController.value > 0) _flipController.reset();
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentOrange,
                        side: const BorderSide(color: AppTheme.accentOrange),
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
            ],
          ),
        ),
      ),
    );
  }
}

/// 3D flip card widget using AnimatedBuilder pattern.
class AnimatedBuilder extends StatelessWidget {
  final Animation<double> animation;
  final Flashcard card;

  const AnimatedBuilder({super.key, required this.animation, required this.card});

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);

    return AnimatedBuilder2(
      listenable: animation,
      builder: (context, child) {
        final angle = animation.value * pi;
        final isFront = animation.value < 0.5;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // Perspective
            ..rotateY(angle),
          child: isFront
              ? _cardFace(appColors, card.front, 'TAP TO REVEAL', Icons.help_outline_rounded, AppTheme.accentBlue)
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(pi),
                  child: _cardFace(appColors, card.back, 'ANSWER', Icons.lightbulb_outline_rounded, AppTheme.accentGreen),
                ),
        );
      },
    );
  }

  Widget _cardFace(AppColors appColors, String text, String label, IconData icon, Color accent) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: accent),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: accent, letterSpacing: 1)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            text,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: appColors.textPrimary, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Reusable animated builder (avoiding name collision with Flutter's AnimatedBuilder).
class AnimatedBuilder2 extends AnimatedWidget {
  final TransitionBuilder builder;

  const AnimatedBuilder2({
    super.key,
    required super.listenable,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return builder(context, null);
  }

  Animation<double> get animation => listenable as Animation<double>;
}

class _SwipeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SwipeButton({required this.icon, required this.label, required this.color, required this.onTap});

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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
