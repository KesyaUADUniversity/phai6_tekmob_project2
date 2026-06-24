import 'package:flutter/material.dart';

import '../models/study_activity.dart';
import '../services/api_service.dart';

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
  late Future<List<StudyActivity>> futureActivities;

  FilterType currentFilter = FilterType.all;

  @override
  void initState() {
    super.initState();

    futureActivities = ApiService.fetchActivities();
  }

  Future<void> refreshData() async {
    setState(() {
      futureActivities = ApiService.fetchActivities();
    });
  }

  Widget filterButton({
    required String text,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF06B6D4) : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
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

  Widget statusBadge(bool completed) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: completed ? Colors.green.shade100 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        completed ? "Completed" : "Pending",
        style: TextStyle(
          color: completed ? Colors.green : Colors.orange,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget activityCard(StudyActivity item) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 18,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () async {
              await ApiService.updateActivity(
                id: item.id,
                completed: !item.completed,
              );

              refreshData();
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: item.completed ? Colors.green : Colors.orange,
                  width: 2,
                ),
                color: item.completed ? Colors.green : Colors.white,
              ),
              child: item.completed
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 22,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.subject,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Durasi: ${item.duration}",
                style: const TextStyle(
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.notes,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              statusBadge(
                item.completed,
              ),
            ],
          )),
          PopupMenuButton(
            icon: const Icon(
              Icons.more_vert,
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text("Delete"),
                onTap: () async {
                  await ApiService.deleteActivity(
                    item.id,
                  );

                  refreshData();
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
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: FutureBuilder<List<StudyActivity>>(
          future: futureActivities,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  snapshot.error.toString(),
                ),
              );
            }

            List<StudyActivity> activities = snapshot.data ?? [];

            if (currentFilter == FilterType.completed) {
              activities = activities
                  .where(
                    (e) => e.completed,
                  )
                  .toList();
            }

            if (currentFilter == FilterType.pending) {
              activities = activities
                  .where(
                    (e) => !e.completed,
                  )
                  .toList();
            }

            return RefreshIndicator(
              onRefresh: refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Progress",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Pantau semua aktivitas belajarmu",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 25),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          filterButton(
                            text: "Semua",
                            selected: currentFilter == FilterType.all,
                            onTap: () {
                              setState(() {
                                currentFilter = FilterType.all;
                              });
                            },
                          ),
                          filterButton(
                            text: "Selesai",
                            selected: currentFilter == FilterType.completed,
                            onTap: () {
                              setState(() {
                                currentFilter = FilterType.completed;
                              });
                            },
                          ),
                          filterButton(
                            text: "Pending",
                            selected: currentFilter == FilterType.pending,
                            onTap: () {
                              setState(() {
                                currentFilter = FilterType.pending;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    ...activities.map(
                      (item) => activityCard(
                        item,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
