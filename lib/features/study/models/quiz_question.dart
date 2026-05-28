/// Model for a quiz question in a subject assessment.
class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] as String,
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        correctIndex: (json['correct_index'] as num).toInt(),
        explanation: json['explanation'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'options': options,
        'correct_index': correctIndex,
        'explanation': explanation,
      };
}

/// Result of a completed quiz session.
class QuizResult {
  final int totalQuestions;
  final int correctAnswers;
  final int timeTakenSecs;
  final List<int> wrongIndices;

  const QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timeTakenSecs,
    required this.wrongIndices,
  });

  int get wrongAnswers => totalQuestions - correctAnswers;
  double get percentage => totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;

  String get grade {
    if (percentage >= 90) return 'Excellent';
    if (percentage >= 75) return 'Good';
    if (percentage >= 60) return 'Pass';
    return 'Needs Work';
  }
}
