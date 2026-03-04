import 'package:flutter/material.dart';
import '../models/index.dart';
import '../providers/index.dart';

class EssayQuestionWidget extends StatefulWidget {
  final Question question;
  final ExamSessionProvider provider;

  const EssayQuestionWidget({
    super.key,
    required this.question,
    required this.provider,
  });

  @override
  State<EssayQuestionWidget> createState() => _EssayQuestionWidgetState();
}

class _EssayQuestionWidgetState extends State<EssayQuestionWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initialText =
        widget.provider.currentSession?.answers[widget.question.id] ?? '';
    _controller = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jawaban Anda:',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Ketik jawaban Anda di sini...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.all(16),
          ),
          onChanged: (value) {
            widget.provider.answerQuestion(widget.question.id, value);
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Tuliskan jawaban dengan jelas dan lengkap',
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
