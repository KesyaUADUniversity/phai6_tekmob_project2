class GoalModel {
  final String id;
  final String title;
  final int targetHours;
  final int currentHours;
  final DateTime deadline;
  final bool completed;

  GoalModel({
    required this.id,
    required this.title,
    required this.targetHours,
    required this.currentHours,
    required this.deadline,
    required this.completed,
  });

  factory GoalModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return GoalModel(
      id: id,
      title: map['title'] ?? '',
      targetHours: map['targetHours'] ?? 0,
      currentHours: map['currentHours'] ?? 0,
      deadline: DateTime.parse(map['deadline']),
      completed: map['completed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "targetHours": targetHours,
      "currentHours": currentHours,
      "deadline": deadline.toIso8601String(),
      "completed": completed,
    };
  }

  double get progress {
    if (targetHours == 0) return 0;
    return currentHours / targetHours;
  }
}