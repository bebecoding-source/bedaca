import 'question.dart';

class ExamSession {
  final String id;
  final String examId;
  final String studentId;
  final String studentName;
  final Map<String, String> answers; // questionId -> answer
  final DateTime startTime;
  final DateTime? endTime;
  final int? score;
  final bool isSubmitted;
  final bool isCompleted;

  ExamSession({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.studentName,
    required this.answers,
    required this.startTime,
    this.endTime,
    this.score,
    this.isSubmitted = false,
    this.isCompleted = false,
  });

  int getDurationInSeconds() {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime).inSeconds;
  }

  int calculateScore(List<Question> questions) {
    int correctCount = 0;
    for (final question in questions) {
      final userAnswer = answers[question.id];
      if (question.type == QuestionType.essay) {
        // Essay answers tidak dihitung otomatis
        continue;
      }
      if (userAnswer != null && userAnswer == question.correctAnswer) {
        correctCount++;
      }
    }
    final percentage = (correctCount / questions.length * 100).toInt();
    return percentage;
  }

  bool isAnswered(String questionId) {
    final answer = answers[questionId];
    return answer != null && answer.isNotEmpty;
  }

  factory ExamSession.fromJson(Map<String, dynamic> json) {
    return ExamSession(
      id: json['id'] as String,
      examId: json['examId'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      answers: Map<String, String>.from(json['answers'] as Map? ?? {}),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      score: json['score'] as int?,
      isSubmitted: json['isSubmitted'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'examId': examId,
      'studentId': studentId,
      'studentName': studentName,
      'answers': answers,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'score': score,
      'isSubmitted': isSubmitted,
      'isCompleted': isCompleted,
    };
  }
}
