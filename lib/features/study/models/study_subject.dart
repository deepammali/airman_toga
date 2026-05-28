enum SubjectStatus { notStarted, inProgress, completed }

extension SubjectStatusX on SubjectStatus {
  String get label {
    switch (this) {
      case SubjectStatus.notStarted:
        return 'Not Started';
      case SubjectStatus.inProgress:
        return 'In Progress';
      case SubjectStatus.completed:
        return 'Completed';
    }
  }
}

/// Computes subject status from progress percentage.
/// 0% → Not Started, 1-99% → In Progress, 100% → Completed
SubjectStatus statusFromProgress(int progress) {
  if (progress <= 0) return SubjectStatus.notStarted;
  if (progress >= 100) return SubjectStatus.completed;
  return SubjectStatus.inProgress;
}

class Chapter {
  final String id;
  final String chapter;
  final bool completed;
  final int? durationMins;
  final String? videoId;
  final String? content;

  const Chapter({
    required this.id,
    required this.chapter,
    required this.completed,
    this.durationMins,
    this.videoId,
    this.content,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        id: json['id'] as String,
        chapter: json['chapter'] as String,
        completed: json['completed'] as bool,
        durationMins: json['duration_mins'] as int?,
        videoId: json['video_id'] as String?,
        content: json['content'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapter': chapter,
        'completed': completed,
        'duration_mins': durationMins,
        'video_id': videoId,
        'content': content,
      };

  Chapter copyWith({bool? completed}) => Chapter(
        id: id,
        chapter: chapter,
        completed: completed ?? this.completed,
        durationMins: durationMins,
        videoId: videoId,
        content: content,
      );
}

class StudySubject {
  final String id;
  final String subject;

  /// Progress: must be between 0 and 100
  final int _progress;
  final int lessonsCompleted;
  final int totalLessons;

  /// Quiz score: must be between 0 and 100
  final int _quizScore;
  final String? colorHex;
  final String? icon;
  final String? description;
  final List<Chapter> chapters;

  StudySubject({
    required this.id,
    required this.subject,
    required int progress,
    required this.lessonsCompleted,
    required this.totalLessons,
    required int quizScore,
    this.colorHex,
    this.icon,
    this.description,
    this.chapters = const [],
  })  : _progress = progress.clamp(0, 100),
        _quizScore = quizScore.clamp(0, 100);

  int get progress => _progress;
  int get quizScore => _quizScore;

  SubjectStatus get status => statusFromProgress(_progress);

  factory StudySubject.fromJson(Map<String, dynamic> json) => StudySubject(
        id: json['id'] as String,
        subject: json['subject'] as String,
        progress: (json['progress'] as num).toInt(),
        lessonsCompleted: (json['lessons_completed'] as num).toInt(),
        totalLessons: (json['total_lessons'] as num).toInt(),
        quizScore: (json['quiz_score'] as num).toInt(),
        colorHex: json['color_hex'] as String?,
        icon: json['icon'] as String?,
        description: json['description'] as String?,
        chapters: (json['chapters'] as List<dynamic>?)
                ?.map((e) => Chapter.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'progress': _progress,
        'lessons_completed': lessonsCompleted,
        'total_lessons': totalLessons,
        'quiz_score': _quizScore,
        'status': status.label,
        'color_hex': colorHex,
        'icon': icon,
        'description': description,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };
}
