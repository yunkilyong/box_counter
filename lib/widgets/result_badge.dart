import 'package:flutter/material.dart';

class ResultBadge extends StatelessWidget {
  final int count;
  final int expectedCount;

  const ResultBadge({
    super.key,
    required this.count,
    required this.expectedCount,
  });

  @override
  Widget build(BuildContext context) {
    final isGood = count == expectedCount;
    final color = isGood ? const Color(0xFF148C3C) : const Color(0xFFC81E1E);
    final label = isGood
        ? '양품  ($count / $expectedCount)'
        : '수량부족  ($count / $expectedCount, ${expectedCount - count}개 부족)';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isGood ? Icons.check_circle : Icons.warning_amber_rounded,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
