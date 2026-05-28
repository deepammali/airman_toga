import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../models/study_subject.dart';

/// GET /toga/study/subjects
/// GET /toga/study/subjects/{id}
class StudyService {
  final _dio = DioClient.instance;

  Future<ApiResponse<List<StudySubject>>> getSubjects() async {
    try {
      final resp = await _dio.get('/toga/study/subjects');
      final list = (resp.data as List<dynamic>)
          .map((e) => StudySubject.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse.ok(list);
    } catch (e) {
      return ApiResponse.err('Failed to load study subjects.');
    }
  }

  Future<ApiResponse<StudySubject>> getSubjectDetail(String id) async {
    try {
      final resp = await _dio.get('/toga/study/subjects/$id');
      final subject = StudySubject.fromJson(resp.data as Map<String, dynamic>);
      return ApiResponse.ok(subject);
    } catch (e) {
      return ApiResponse.err('Failed to load subject details.');
    }
  }
}
