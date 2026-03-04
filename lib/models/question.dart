class Question {
  final String id;
  final String examId;
  final int number;
  final String text;
  final QuestionType type;
  final List<String> options; // Untuk pilihan ganda
  final String? correctAnswer;

  Question({
    required this.id,
    required this.examId,
    required this.number,
    required this.text,
    required this.type,
    this.options = const [],
    this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      examId: json['examId'] as String,
      number: json['number'] as int,
      text: json['text'] as String,
      type: QuestionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => QuestionType.multipleChoice,
      ),
      options: List<String>.from(json['options'] as List? ?? []),
      correctAnswer: json['correctAnswer'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'examId': examId,
      'number': number,
      'text': text,
      'type': type.name,
      'options': options,
      'correctAnswer': correctAnswer,
    };
  }
}

enum QuestionType { multipleChoice, essay, trueOrFalse }
