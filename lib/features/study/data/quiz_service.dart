import 'package:dio/dio.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../models/quiz_question.dart';

class QuizService {
  final Dio _dio;

  QuizService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResponse<List<QuizQuestion>>> getQuestions(String subjectId) async {
    try {
      final response = await _dio.get('/toga/study/subjects/$subjectId/quiz');
      
      final data = response.data as List<dynamic>;
      final questions = data.map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>)).toList();
      
      return ApiResponse.ok(questions);
    } catch (e) {
      if (e is DioException && e.error != null) {
        return ApiResponse.err(e.error.toString());
      }
      return ApiResponse.err('Failed to load quiz questions');
    }
  }
}
