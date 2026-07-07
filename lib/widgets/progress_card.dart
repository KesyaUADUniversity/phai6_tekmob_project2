import 'package:flutter/material.dart';
import '../models/study_activity.dart';

class ProgressCard extends StatelessWidget {
  final StudyActivity activity;
  final VoidCallback onCheck;
  final VoidCallback onDelete;

  const ProgressCard({
    super.key,
    required this.activity,
    required this.onCheck,
    required this.onDelete,
  });

  bool get isCompleted => activity.completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1FAF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFE8D3)),
      ),
      child: Row(
        children: [

          GestureDetector(
            onTap: onCheck,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? const Color(0xFF16A34A)
                    : Colors.white,
                border: Border.all(
                  color: const Color(0xFF16A34A),
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check,
                      color: Colors.white, size: 18)
                  : const Icon(Icons.radio_button_unchecked,
                      color: Colors.grey, size: 18),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  activity.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  activity.subject,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "⏱ ${activity.duration} jam",
                  style: const TextStyle(fontSize: 13),
                ),

                const SizedBox(height: 6),

                Text(
                  isCompleted ? "Completed" : "Pending",
                  style: TextStyle(
                    fontSize: 12,
                    color: isCompleted
                        ? Colors.green
                        : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}