import 'question.dart';

class Exam {
  final String id;
  final String title;
  final String description;
  final int durationInMinutes;
  final int totalQuestions;
  final List<Question> questions;
  final bool isPublished;
  final DateTime? createdAt;

  Exam({
    required this.id,
    required this.title,
    required this.description,
    required this.durationInMinutes,
    required this.totalQuestions,
    required this.questions,
    this.isPublished = false,
    this.createdAt,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      durationInMinutes: json['durationInMinutes'] as int,
      totalQuestions: json['totalQuestions'] as int,
      questions:
          (json['questions'] as List?)
              ?.map((q) => Question.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
      isPublished: json['isPublished'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'durationInMinutes': durationInMinutes,
      'totalQuestions': totalQuestions,
      'questions': questions.map((q) => q.toJson()).toList(),
      'isPublished': isPublished,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
