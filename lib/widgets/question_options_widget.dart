import 'package:flutter/material.dart';
import '../models/index.dart';
import '../providers/index.dart';

class QuestionOptionsWidget extends StatelessWidget {
  final Question question;
  final ExamSessionProvider provider;

  const QuestionOptionsWidget({
    super.key,
    required this.question,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final selectedAnswer = provider.currentSession?.answers[question.id];

    return Column(
      children: [
        ...question.options.map((option) {
          final isSelected = selectedAnswer == option;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () {
                provider.answerQuestion(question.id, option);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color: isSelected ? Colors.blue.shade50 : Colors.white,
                ),
                child: Row(
                  children: [
                    Radio<String>(
                      value: option,
                      groupValue: selectedAnswer,
                      onChanged: (value) {
                        if (value != null) {
                          provider.answerQuestion(question.id, value);
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        option,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
