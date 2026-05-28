import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/quiz_service.dart';
import '../models/quiz_question.dart';

final quizServiceProvider = Provider<QuizService>((ref) {
  return QuizService();
});

final quizQuestionsProvider = FutureProvider.family<List<QuizQuestion>, String>((ref, subjectId) async {
  final service = ref.watch(quizServiceProvider);
  final response = await service.getQuestions(subjectId);
  
  if (!response.success || response.data == null) {
    throw Exception(response.error ?? 'Failed to load questions');
  }
  
  return response.data!;
});
