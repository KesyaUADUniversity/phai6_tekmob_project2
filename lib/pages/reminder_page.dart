import 'package:flutter/material.dart';
import '../models/reminder_model.dart';
import '../services/firestore_service.dart';

class ReminderPage extends StatelessWidget {
  ReminderPage({super.key});

  final FirestoreService firestoreService = FirestoreService();

  // =========================
  // ADD REMINDER DIALOG
  // =========================
  void _showAddReminder(BuildContext context) {
    final titleController = TextEditingController();
    final timeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Reminder"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Judul Reminder",
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: timeController,
                decoration: const InputDecoration(
                  labelText: "Jam (contoh 08:00)",
                ),
              ),
            ],
          ),
          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
              ),
              onPressed: () async {
                await firestoreService.addReminder(
                  title: titleController.text,
                  time: timeController.text,
                );

                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF8),

      // =========================
      // 🔥 ADD BUTTON (INI YANG KAMU CARI)
      // =========================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF16A34A),
        child: const Icon(Icons.add),
        onPressed: () {
          _showAddReminder(context);
        },
      ),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          "Reminder",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: StreamBuilder<List<ReminderModel>>(
        stream: firestoreService.getReminders(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reminders = snapshot.data!;

          if (reminders.isEmpty) {
            return const Center(
              child: Text("Belum ada reminder"),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFBFE8D3),
                    ),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.notifications_active,
                        color: Color(0xFF16A34A),
                        size: 30,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Stay consistent with your study schedule 🌿",
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Today Reminders",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: ListView.builder(
                    itemCount: reminders.length,
                    itemBuilder: (context, index) {
                      final item = reminders[index];

                      return reminderCard(
                        item: item,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget reminderCard({required ReminderModel item}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBFE8D3)),
      ),
      child: Row(
        children: [

          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.alarm,
              color: Color(0xFF16A34A),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Jam ${item.time}",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          Switch(
            value: item.active,
            activeColor: const Color(0xFF16A34A),
            onChanged: (val) {
              firestoreService.toggleReminder(item.id, val);
            },
          ),
        ],
      ),
    );
  }
}