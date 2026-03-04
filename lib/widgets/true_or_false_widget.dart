import 'package:flutter/material.dart';
import '../models/index.dart';
import '../providers/index.dart';

class TrueOrFalseWidget extends StatelessWidget {
  final Question question;
  final ExamSessionProvider provider;

  const TrueOrFalseWidget({
    super.key,
    required this.question,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final selectedAnswer = provider.currentSession?.answers[question.id];

    return Row(
      children: [
        Expanded(
          child: _AnswerButton(
            label: 'Benar',
            isSelected: selectedAnswer == 'Benar',
            onPressed: () {
              provider.answerQuestion(question.id, 'Benar');
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _AnswerButton(
            label: 'Salah',
            isSelected: selectedAnswer == 'Salah',
            onPressed: () {
              provider.answerQuestion(question.id, 'Salah');
            },
          ),
        ),
      ],
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const _AnswerButton({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        backgroundColor: isSelected ? Colors.blue : Colors.grey.shade200,
        foregroundColor: isSelected ? Colors.white : Colors.black87,
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
