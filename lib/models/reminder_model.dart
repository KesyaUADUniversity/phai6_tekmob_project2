class ReminderModel {
  final String id;
  final String title;
  final String time;
  final bool active;

  ReminderModel({
    required this.id,
    required this.title,
    required this.time,
    required this.active,
  });

  factory ReminderModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ReminderModel(
      id: id,
      title: data['title'] ?? '',
      time: data['time'] ?? '',
      active: data['active'] ?? true,
    );
  }
}