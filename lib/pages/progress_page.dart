import 'package:flutter/material.dart';

import '../models/study_activity.dart';
import '../services/firestore_service.dart';

enum FilterType {
  all,
  completed,
  pending,
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  final FirestoreService firestoreService = FirestoreService();

  FilterType currentFilter = FilterType.all;

  // =========================
  // FILTER BUTTON
  // =========================
  Widget filterButton({
    required String text,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF16A34A)
                : const Color(0xFFF1FAF5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // STATUS BADGE
  // =========================
  Widget statusBadge(bool isCompleted) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isCompleted
            ? const Color(0xFFD1FAE5)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isCompleted ? "Completed" : "Pending",
        style: TextStyle(
          color: isCompleted ? Colors.green : Colors.orange,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =========================
  // CARD
  // =========================
  Widget activityCard(StudyActivity item) {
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
            onTap: () async {
              await firestoreService.updateActivity(
                item.id,
                !item.completed,
              );
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.completed
                    ? Colors.green
                    : Colors.white,
                border: Border.all(color: Colors.green),
              ),
              child: Icon(
                item.completed
                    ? Icons.check
                    : Icons.radio_button_unchecked,
                color: item.completed
                    ? Colors.white
                    : Colors.grey,
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subject,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Text("⏱ ${item.duration} jam"),
                const SizedBox(height: 8),
                statusBadge(item.completed),
              ],
            ),
          ),

          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text("Delete"),
                onTap: () async {
                  await firestoreService
                      .deleteActivity(item.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF8),
      body: SafeArea(
        child: StreamBuilder<List<StudyActivity>>(
          stream: firestoreService.getActivities(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final activities = snapshot.data ?? [];

            // FILTER
            List<StudyActivity> filtered = activities;

            if (currentFilter == FilterType.completed) {
              filtered = activities
                  .where((e) => e.completed)
                  .toList();
            }

            if (currentFilter == FilterType.pending) {
              filtered = activities
                  .where((e) => !e.completed)
                  .toList();
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  const Text(
                    "Progress",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      filterButton(
                        text: "All",
                        selected:
                            currentFilter ==
                                FilterType.all,
                        onTap: () => setState(() {
                          currentFilter =
                              FilterType.all;
                        }),
                      ),
                      filterButton(
                        text: "Done",
                        selected:
                            currentFilter ==
                                FilterType.completed,
                        onTap: () => setState(() {
                          currentFilter =
                              FilterType.completed;
                        }),
                      ),
                      filterButton(
                        text: "Pending",
                        selected:
                            currentFilter ==
                                FilterType.pending,
                        onTap: () => setState(() {
                          currentFilter =
                              FilterType.pending;
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  if (filtered.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text(
                          "Belum ada aktivitas",
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filtered.map(activityCard),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}