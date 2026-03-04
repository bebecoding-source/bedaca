import 'package:flutter/material.dart';
import '../models/index.dart';

class ExamSessionProvider extends ChangeNotifier {
  ExamSession? _currentSession;
  Exam? _currentExam;
  int _currentQuestionIndex = 0;
  int _timeRemainingInSeconds = 0;

  ExamSession? get currentSession => _currentSession;
  Exam? get currentExam => _currentExam;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get timeRemainingInSeconds => _timeRemainingInSeconds;

  Question? get currentQuestion =>
      _currentExam != null &&
          _currentQuestionIndex < _currentExam!.questions.length
      ? _currentExam!.questions[_currentQuestionIndex]
      : null;

  void startExam(Exam exam, String studentId, String studentName) {
    _currentExam = exam;
    _timeRemainingInSeconds = exam.durationInMinutes * 60;
    _currentQuestionIndex = 0;
    _currentSession = ExamSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      examId: exam.id,
      studentId: studentId,
      studentName: studentName,
      answers: {},
      startTime: DateTime.now(),
    );
    notifyListeners();
  }

  void answerQuestion(String questionId, String answer) {
    if (_currentSession != null) {
      _currentSession!.answers[questionId] = answer;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentExam != null &&
        _currentQuestionIndex < _currentExam!.questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void goToQuestion(int index) {
    if (_currentExam != null &&
        index >= 0 &&
        index < _currentExam!.questions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void updateTimeRemaining(int seconds) {
    _timeRemainingInSeconds = seconds;
    notifyListeners();
  }

  bool isQuestionAnswered(String questionId) {
    return _currentSession?.isAnswered(questionId) ?? false;
  }

  void submitExam() {
    if (_currentSession != null && _currentExam != null) {
      final score = _currentSession!.calculateScore(_currentExam!.questions);
      _currentSession = ExamSession(
        id: _currentSession!.id,
        examId: _currentSession!.examId,
        studentId: _currentSession!.studentId,
        studentName: _currentSession!.studentName,
        answers: _currentSession!.answers,
        startTime: _currentSession!.startTime,
        endTime: DateTime.now(),
        score: score,
        isSubmitted: true,
        isCompleted: true,
      );
      notifyListeners();
    }
  }

  void resetExam() {
    _currentSession = null;
    _currentExam = null;
    _currentQuestionIndex = 0;
    _timeRemainingInSeconds = 0;
    notifyListeners();
  }
}
