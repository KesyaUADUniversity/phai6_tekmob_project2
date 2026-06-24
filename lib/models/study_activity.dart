class StudyActivity {
  final String id;
  final String subject;
  final String title;
  final String duration;
  final String notes;
  final bool completed;

  StudyActivity({
    required this.id,
    required this.subject,
    required this.title,
    required this.duration,
    required this.notes,
    required this.completed,
  });

  factory StudyActivity.fromJson(
    Map<String, dynamic> json,
  ) {
    return StudyActivity(
      id: json['id'].toString(),
      subject: json['subject'] ?? '',
      title: json['title'] ?? '',
      duration: json['duration'] ?? '',
      notes: json['notes'] ?? '',
      completed: json['completed'] ?? false,
    );
  }
}
