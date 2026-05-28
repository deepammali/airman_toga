import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../models/study_subject.dart';
import '../providers/study_provider.dart';

class ChapterContentScreen extends ConsumerStatefulWidget {
  final String subjectId;
  final Chapter chapter;

  const ChapterContentScreen({
    super.key,
    required this.subjectId,
    required this.chapter,
  });

  @override
  ConsumerState<ChapterContentScreen> createState() => _ChapterContentScreenState();
}

class _ChapterContentScreenState extends ConsumerState<ChapterContentScreen> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.chapter.videoId != null) {
      _controller = YoutubePlayerController(
        initialVideoId: widget.chapter.videoId!,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
        ),
      );
    }
  }

  @override
  void deactivate() {
    // Pauses video while navigating to next page.
    _controller?.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller != null) {
      return YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: _controller!,
          showVideoProgressIndicator: true,
          progressIndicatorColor: AppTheme.accentBlue,
        ),
        builder: (context, player) {
          return _buildScaffold(context, player: player);
        },
      );
    } else {
      return _buildScaffold(context);
    }
  }

  Widget _buildScaffold(BuildContext context, {Widget? player}) {
    final appColors = AppColors.of(context);
    final completionState = ref.watch(chapterCompletionProvider(widget.subjectId));
    final isCompleted = completionState[widget.chapter.id] ?? widget.chapter.completed;

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.surface,
        title: Text(
          widget.chapter.chapter,
          style: TextStyle(color: appColors.textPrimary, fontSize: 18),
        ),
        iconTheme: IconThemeData(color: appColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (player != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: player,
              ),
              const SizedBox(height: 24),
            ],
            Text(
              'Chapter Content',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: appColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.chapter.content ?? 'No content available for this chapter.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: appColors.textSecondary,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: isCompleted ? 'Mark as Uncompleted' : 'Mark as Completed',
                variant: isCompleted ? AppButtonVariant.outline : AppButtonVariant.primary,
                onPressed: () {
                  ref.read(chapterCompletionProvider(widget.subjectId).notifier).toggle(widget.chapter.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isCompleted ? 'Chapter uncompleted' : 'Chapter marked as complete'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
