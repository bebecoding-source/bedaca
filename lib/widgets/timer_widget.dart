import 'package:flutter/material.dart';

class TimerWidget extends StatelessWidget {
  final int minutes;
  final int seconds;
  final bool isLowTime;

  const TimerWidget({
    super.key,
    required this.minutes,
    required this.seconds,
    this.isLowTime = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isLowTime ? Colors.red.shade100 : Colors.white,
        border: Border.all(
          color: isLowTime ? Colors.red : Colors.grey.shade300,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Sisa Waktu',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Text(
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isLowTime ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
