import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/goal_service.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final subjectController = TextEditingController();
  final titleController = TextEditingController();
  final durationController = TextEditingController();
  final notesController = TextEditingController();
  final goalController = TextEditingController();

  bool isLoading = false;

  final FirestoreService firestoreService = FirestoreService();

  Future<void> saveActivity() async {
    setState(() {
      isLoading = true;
    });

    try {
      int hours = int.tryParse(durationController.text) ?? 0;

      // =============================
      // SIMPAN KE FIRESTORE
      // =============================
      await firestoreService.addActivity(
        subject: subjectController.text,
        title: titleController.text,
        duration: hours,
        notes: notesController.text,
      );

      // =============================
      // UPDATE WEEKLY GOAL
      // =============================
      if (goalController.text.isNotEmpty && hours > 0) {
        final goalService = GoalService();

        final goalId =
            await goalService.findGoalIdByTitle(goalController.text);

        if (goalId != null) {
          await goalService.addStudyHours(
            id: goalId,
            hours: hours,
          );
        } else {
          await goalService.addGoal(
            title: goalController.text,
            targetHours: 10,
            deadline: DateTime.now().add(
              const Duration(days: 7),
            ),
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Activity berhasil disimpan"),
          ),
        );
      }

      subjectController.clear();
      titleController.clear();
      durationController.clear();
      notesController.clear();
      goalController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Activity Tracker",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                "Catat aktivitas belajar kamu",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFBFE8D3),
                  ),
                ),
                child: Column(
                  children: [

                    buildField(
                      "📘 Mata Kuliah",
                      subjectController,
                    ),

                    buildField(
                      "🧠 Judul Aktivitas",
                      titleController,
                    ),

                    buildField(
                      "⏱ Durasi (Jam)",
                      durationController,
                    ),

                    buildField(
                      "🎯 Weekly Goal",
                      goalController,
                    ),

                    buildField(
                      "📝 Catatan",
                      notesController,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : saveActivity,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Simpan Activity",
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF1FAF5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}