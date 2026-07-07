class StudyActivity {
  final String id;
  final String subject;
  final String title;
  final int duration;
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

  factory StudyActivity.fromFirestore(String id, Map<String, dynamic> data) {
    return StudyActivity(
      id: id,
      subject: data['subject'] ?? '',
      title: data['title'] ?? '',
      duration: data['duration'] ?? 0,
      notes: data['notes'] ?? '',
      completed: data['completed'] ?? false,
    );
  }
}