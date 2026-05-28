import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../features/study/models/study_subject.dart';
import '../../features/notes/models/study_note.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? bgColor;
  final double? fontSize;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.bgColor,
    this.fontSize,
  });

  factory StatusBadge.fromSubjectStatus(SubjectStatus status) {
    switch (status) {
      case SubjectStatus.notStarted:
        return const StatusBadge(
          label: 'Not Started',
          color: Color(0xFF9CA3AF),
          bgColor: Color(0x269CA3AF),
        );
      case SubjectStatus.inProgress:
        return StatusBadge(
          label: status.label,
          color: AppTheme.accentBlue,
          bgColor: AppTheme.accentBlue.withValues(alpha: 0.15),
        );
      case SubjectStatus.completed:
        return StatusBadge(
          label: status.label,
          color: AppTheme.accentGreen,
          bgColor: AppTheme.accentGreen.withValues(alpha: 0.15),
        );
    }
  }

  factory StatusBadge.fromSyncStatus(SyncStatus status) {
    switch (status) {
      case SyncStatus.pendingSync:
        return StatusBadge(
          label: status.label,
          color: AppTheme.accentOrange,
          bgColor: AppTheme.accentOrange.withValues(alpha: 0.15),
        );
      case SyncStatus.syncing:
        return StatusBadge(
          label: status.label,
          color: AppTheme.accentBlue,
          bgColor: AppTheme.accentBlue.withValues(alpha: 0.15),
        );
      case SyncStatus.synced:
        return StatusBadge(
          label: status.label,
          color: AppTheme.accentGreen,
          bgColor: AppTheme.accentGreen.withValues(alpha: 0.15),
        );
      case SyncStatus.failed:
        return StatusBadge(
          label: status.label,
          color: AppTheme.accentRed,
          bgColor: AppTheme.accentRed.withValues(alpha: 0.15),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor ?? color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize ?? 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
