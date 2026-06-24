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

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: activity.completed ? Colors.green : Colors.orange,
          child: Icon(
            activity.completed ? Icons.check : Icons.pending,
            color: Colors.white,
          ),
        ),
        title: Text(activity.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activity.subject),
            Text(activity.duration),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onCheck,
              icon: Icon(
                activity.completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: activity.completed ? Colors.green : Colors.grey,
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
