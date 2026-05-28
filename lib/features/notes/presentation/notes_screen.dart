import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/study_note.dart';
import '../providers/notes_provider.dart';

const _subjects = [
  'Meteorology',
  'Air Regulations',
  'Navigation',
  'Technical General',
  'Technical Specific',
  'Air Navigation',
  'RTR / Communication',
];

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final subject = ref.read(selectedSubjectForNoteProvider);

    if (title.isEmpty || content.isEmpty) {
      _showSnack('Title and content are required.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    final success = await ref.read(notesProvider.notifier).saveNote(
          title: title,
          content: content,
          subject: subject,
        );
    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        _titleController.clear();
        _contentController.clear();
        _showSnack('Note saved locally ✓');
      } else {
        _showSnack('Failed to save note.', isError: true);
      }
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppTheme.accentRed : AppTheme.accentGreen,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);
    final selectedSubject = ref.watch(selectedSubjectForNoteProvider);
    final appColors = AppColors.of(context);

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        title: const Text('Study Notes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Compose Section
          _buildComposeSection(appColors, selectedSubject).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 28),

          // Notes List
          Row(
            children: [
              Text(
                'Saved Notes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: appColors.textPrimary),
              ),
              const Spacer(),
              notesAsync.when(
                data: (notes) => Text(
                  '${notes.length} note${notes.length == 1 ? '' : 's'}',
                  style: TextStyle(fontSize: 12, color: appColors.textMuted),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          notesAsync.when(
            loading: () => const LoadingState(message: 'Loading notes...'),
            error: (e, _) => ErrorState(message: e.toString()),
            data: (notes) {
              if (notes.isEmpty) {
                return EmptyState(
                  icon: Icons.note_alt_outlined,
                  title: 'No notes yet',
                  subtitle: 'Write your first study note above.',
                );
              }
              return Column(
                children: notes
                    .asMap()
                    .entries
                    .map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _NoteCard(note: e.value, index: e.key),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildComposeSection(AppColors appColors, String selectedSubject) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: appColors.border),
        boxShadow: [
          BoxShadow(color: appColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, size: 18, color: primary),
              const SizedBox(width: 8),
              Text(
                'New Study Note',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Subject Selector
          DropdownButtonFormField<String>(
            initialValue: selectedSubject,
            dropdownColor: appColors.surfaceAlt,
            decoration: InputDecoration(
              labelText: 'Subject',
              prefixIcon: Icon(Icons.subject_rounded, size: 18, color: appColors.textMuted),
            ),
            items: _subjects
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s, style: TextStyle(color: appColors.textPrimary, fontSize: 14)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) ref.read(selectedSubjectForNoteProvider.notifier).state = v;
            },
          ),
          const SizedBox(height: 12),

          // Title
          TextField(
            controller: _titleController,
            style: TextStyle(color: appColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Note Title',
              hintText: 'e.g. Cumulonimbus clouds',
              prefixIcon: Icon(Icons.title_rounded, size: 18, color: appColors.textMuted),
            ),
          ),
          const SizedBox(height: 12),

          // Content
          TextField(
            controller: _contentController,
            style: TextStyle(color: appColors.textPrimary, fontSize: 14),
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: 'Content',
              hintText: 'Write your notes here...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),

          // Save Button
          AppButton(
            label: 'Save Note',
            icon: Icons.save_outlined,
            onPressed: _isSaving ? null : _saveNote,
            isLoading: _isSaving,
            fullWidth: true,
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends ConsumerStatefulWidget {
  final StudyNote note;
  final int index;

  const _NoteCard({required this.note, required this.index});

  @override
  ConsumerState<_NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends ConsumerState<_NoteCard> {
  bool _isSyncing = false;

  Future<void> _sync() async {
    if (widget.note.syncStatus == SyncStatus.syncing || widget.note.syncStatus == SyncStatus.synced) return;
    setState(() => _isSyncing = true);
    final error = await ref.read(notesProvider.notifier).syncNote(widget.note.id);
    if (mounted) {
      setState(() => _isSyncing = false);
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note synced successfully ✓'),
            backgroundColor: AppTheme.accentGreen,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Sync failed — note saved locally. Tap retry.'),
            backgroundColor: AppTheme.accentRed,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _sync,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    final syncStatus = _isSyncing ? SyncStatus.syncing : note.syncStatus;
    final appColors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note.subject,
                      style: TextStyle(fontSize: 11, color: appColors.textMuted),
                    ),
                  ],
                ),
              ),
              StatusBadge.fromSyncStatus(syncStatus),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            note.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: appColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.access_time_outlined, size: 12, color: appColors.textMuted),
              const SizedBox(width: 4),
              Text(
                _formatTime(note.createdAt),
                style: TextStyle(fontSize: 11, color: appColors.textMuted),
              ),
              const Spacer(),
              if (syncStatus == SyncStatus.synced && note.syncedAt != null) ...[
                const Icon(Icons.cloud_done_rounded, size: 12, color: AppTheme.accentGreen),
                const SizedBox(width: 4),
                Text(
                  'Synced ${_formatTime(note.syncedAt!)}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.accentGreen),
                ),
              ] else if (syncStatus != SyncStatus.syncing) ...[
                AppButton(
                  label: syncStatus == SyncStatus.failed ? 'Retry' : 'Sync',
                  icon: syncStatus == SyncStatus.failed ? Icons.refresh_rounded : Icons.cloud_upload_outlined,
                  onPressed: _isSyncing ? null : _sync,
                  isLoading: _isSyncing,
                  variant: syncStatus == SyncStatus.failed ? AppButtonVariant.danger : AppButtonVariant.outline,
                  height: 32,
                ),
              ] else ...[
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentBlue),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: appColors.surface,
                      title: Text('Delete Note?', style: TextStyle(color: appColors.textPrimary)),
                      content: Text(
                        'This will permanently delete the note.',
                        style: TextStyle(color: appColors.textSecondary),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text('Cancel', style: TextStyle(color: appColors.textMuted)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete', style: TextStyle(color: AppTheme.accentRed)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && mounted) {
                    await ref.read(notesProvider.notifier).deleteNote(note.id);
                  }
                },
                child: Icon(Icons.delete_outline_rounded, size: 18, color: appColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 50 * widget.index), duration: 300.ms)
        .slideX(begin: 0.03, end: 0, delay: Duration(milliseconds: 50 * widget.index));
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}
