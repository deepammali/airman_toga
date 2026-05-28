import 'package:flutter_test/flutter_test.dart';
import 'package:airman_toga/features/study/models/study_subject.dart';

void main() {
  group('Study Progress Status Tests', () {
    test('Progress 0 should be Not Started', () {
      expect(statusFromProgress(0), SubjectStatus.notStarted);
    });

    test('Progress 1 should be In Progress', () {
      expect(statusFromProgress(1), SubjectStatus.inProgress);
    });

    test('Progress 50 should be In Progress', () {
      expect(statusFromProgress(50), SubjectStatus.inProgress);
    });

    test('Progress 99 should be In Progress', () {
      expect(statusFromProgress(99), SubjectStatus.inProgress);
    });

    test('Progress 100 should be Completed', () {
      expect(statusFromProgress(100), SubjectStatus.completed);
    });
  });

  group('StudySubject Progress Validation', () {
    test('Progress greater than 100 should be clamped to 100', () {
      final subject = StudySubject(
        id: 'test',
        subject: 'Test Subject',
        progress: 150, // invalid - should be clamped
        lessonsCompleted: 10,
        totalLessons: 10,
        quizScore: 50,
      );
      expect(subject.progress, 100);
      expect(subject.status, SubjectStatus.completed);
    });

    test('Negative progress should be clamped to 0', () {
      final subject = StudySubject(
        id: 'test',
        subject: 'Test Subject',
        progress: -10,
        lessonsCompleted: 0,
        totalLessons: 10,
        quizScore: 0,
      );
      expect(subject.progress, 0);
      expect(subject.status, SubjectStatus.notStarted);
    });

    test('Quiz score greater than 100 should be clamped to 100', () {
      final subject = StudySubject(
        id: 'test',
        subject: 'Test Subject',
        progress: 50,
        lessonsCompleted: 5,
        totalLessons: 10,
        quizScore: 200, // invalid
      );
      expect(subject.quizScore, 100);
    });

    test('StudySubject fromJson/toJson roundtrip', () {
      final json = {
        'id': 'sub_001',
        'subject': 'Meteorology',
        'progress': 72,
        'lessons_completed': 18,
        'total_lessons': 25,
        'quiz_score': 81,
        'status': 'In Progress',
        'color_hex': '#3B82F6',
        'icon': 'cloud',
        'description': null,
        'chapters': [],
      };
      final subject = StudySubject.fromJson(json);
      expect(subject.id, 'sub_001');
      expect(subject.subject, 'Meteorology');
      expect(subject.progress, 72);
      expect(subject.quizScore, 81);
      expect(subject.status, SubjectStatus.inProgress);

      final encoded = subject.toJson();
      expect(encoded['id'], 'sub_001');
      expect(encoded['progress'], 72);
    });
  });
}
