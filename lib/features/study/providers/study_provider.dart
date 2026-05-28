import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/study_service.dart';
import '../models/study_subject.dart';

final studyServiceProvider = Provider<StudyService>((ref) => StudyService());

// All subjects
final studySubjectsProvider = FutureProvider.autoDispose<List<StudySubject>>((ref) async {
  ref.keepAlive();
  final service = ref.watch(studyServiceProvider);
  final resp = await service.getSubjects();
  if (resp.hasData) return resp.data!;
  throw Exception(resp.error ?? 'Unknown error');
});

// Subject detail by ID
final subjectDetailProvider =
    FutureProvider.autoDispose.family<StudySubject, String>((ref, id) async {
  final service = ref.watch(studyServiceProvider);
  final resp = await service.getSubjectDetail(id);
  if (resp.hasData) return resp.data!;
  throw Exception(resp.error ?? 'Unknown error');
});

// Filter state for study subjects screen
final subjectFilterProvider = StateProvider.autoDispose<SubjectStatus?>((ref) => null);
final subjectSearchProvider = StateProvider.autoDispose<String>((ref) => '');

// Filtered subjects derived provider
final filteredSubjectsProvider =
    Provider.autoDispose<AsyncValue<List<StudySubject>>>((ref) {
  final subjects = ref.watch(studySubjectsProvider);
  final filter = ref.watch(subjectFilterProvider);
  final search = ref.watch(subjectSearchProvider).toLowerCase();

  return subjects.whenData((list) {
    var filtered = list;
    if (filter != null) {
      filtered = filtered.where((s) => s.status == filter).toList();
    }
    if (search.isNotEmpty) {
      filtered = filtered.where((s) => s.subject.toLowerCase().contains(search)).toList();
    }
    return filtered;
  });
});

// Local chapter completion state (for bonus feature)
final chapterCompletionProvider =
    StateNotifierProvider.autoDispose.family<ChapterCompletionNotifier, Map<String, bool>, String>(
  (ref, subjectId) => ChapterCompletionNotifier(),
);

class ChapterCompletionNotifier extends StateNotifier<Map<String, bool>> {
  ChapterCompletionNotifier() : super({});

  void init(List<dynamic> chapters) {
    // chapters: List<Chapter>
    state = {for (final c in chapters) c.id: c.completed};
  }

  void toggle(String chapterId) {
    state = {...state, chapterId: !(state[chapterId] ?? false)};
  }

  bool isCompleted(String chapterId) => state[chapterId] ?? false;
}

final quizScoreProvider =
    StateNotifierProvider.family<QuizScoreNotifier, int?, String>(
  (ref, subjectId) => QuizScoreNotifier(subjectId),
);

class QuizScoreNotifier extends StateNotifier<int?> {
  final String subjectId;
  QuizScoreNotifier(this.subjectId) : super(null) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt('quiz_score_$subjectId');
  }

  Future<void> updateScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quiz_score_$subjectId', score);
    state = score;
  }
}
