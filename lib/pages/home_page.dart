import 'package:flutter/material.dart';
import '../models/study_activity.dart';
import '../services/firestore_service.dart';
import 'reminder_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final FirestoreService firestoreService = FirestoreService();

  // =========================
  Widget overviewCard({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1FAF5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBFE8D3)),
      ),
      child: Column(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<StudyActivity>>(
      stream: firestoreService.getActivities(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final activities = snapshot.data ?? [];

        final totalHours = activities.fold<int>(
          0,
          (sum, item) => sum + item.duration,
        );

        final completed =
            activities.where((e) => e.completed).length;

        final progress = activities.isEmpty
            ? 0.0
            : completed / activities.length;

        return Scaffold(
          backgroundColor: const Color(0xFFF6FBF8),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // =========================
                  // HEADER + NOTIFICATION
                  // =========================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "🌿 Good Morning",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Let’s track your learning today",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),

                      // 🔔 NOTIF + BADGE REALTIME
                      StreamBuilder<int>(
                        stream: firestoreService.getActiveReminderCount(),
                        builder: (context, snapshot) {
                          final count = snapshot.data ?? 0;

                          return Stack(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.notifications_none,
                                  size: 28,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReminderPage(),
                                    ),
                                  );
                                },
                              ),

                              if (count > 0)
                                Positioned(
                                  right: 10,
                                  top: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      count.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // =========================
                  // OVERVIEW
                  // =========================
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFBFE8D3)),
                    ),
                    child: Column(
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Overview",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        Row(
                          children: [
                            Expanded(
                              child: overviewCard(
                                icon: Icons.menu_book,
                                color: Colors.green,
                                value: activities.length.toString(),
                                label: "Activities",
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: overviewCard(
                                icon: Icons.timer,
                                color: Colors.blue,
                                value: "${totalHours}h",
                                label: "Study Time",
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: overviewCard(
                                icon: Icons.trending_up,
                                color: Colors.purple,
                                value:
                                    "${(progress * 100).toStringAsFixed(0)}%",
                                label: "Progress",
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // =========================
                  // PROGRESS
                  // =========================
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFBFE8D3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text(
                          "Progress This Week",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "${(progress * 100).toStringAsFixed(0)}%",
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16A34A),
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          "Keep going, you're doing great 🌿",
                          style: TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 15),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: Color(0xFFE5F5EC),
                            color: Color(0xFF16A34A),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "$completed dari ${activities.length} aktivitas selesai",
                          style: const TextStyle(color: Colors.grey),
                        ),

                        Text(
                          "$totalHours jam belajar",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}