import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AchievementPage extends StatefulWidget {
  const AchievementPage({super.key});

  @override
  State<AchievementPage> createState() => _AchievementPageState();
}

class _AchievementPageState extends State<AchievementPage> {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  Future<Map<String, dynamic>> getStatistics() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('activities')
        .get();

    int totalActivity = snapshot.docs.length;
    int completed = 0;
    double totalHours = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();

      if (data['completed'] == true) {
        completed++;
      }

      if (data['hours'] != null) {
        totalHours +=
            double.tryParse(data['hours'].toString()) ?? 0;
      }
    }

    return {
      'total': totalActivity,
      'completed': completed,
      'hours': totalHours,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,

        title: const Text(
          "Achievements",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        centerTitle: true,
      ),

      body: FutureBuilder<Map<String, dynamic>>(
        future: getStatistics(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!;

          final total = data['total'];
          final completed = data['completed'];
          final hours = data['hours'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                const Text(
                  "Your Progress",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  padding:
                      const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(25),

                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                      ),
                    ],
                  ),

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceAround,

                    children: [

                      statisticItem(
                        "Activities",
                        total.toString(),
                      ),

                      statisticItem(
                        "Completed",
                        completed.toString(),
                      ),

                      statisticItem(
                        "Hours",
                        hours.toString(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  "Achievements",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                achievementCard(
                  title: "🏅 First Step",
                  description:
                      "Complete your first activity.",
                  progress:
                      completed >= 1 ? 1 : completed / 1,
                  unlocked: completed >= 1,
                ),

                achievementCard(
                  title: "🥉 Beginner Learner",
                  description:
                      "Complete 5 learning activities.",
                  progress:
                      completed >= 5
                          ? 1
                          : completed / 5,
                  unlocked: completed >= 5,
                ),

                achievementCard(
                  title: "🥈 Consistent Learner",
                  description:
                      "Study for 10 hours.",
                  progress:
                      hours >= 10
                          ? 1
                          : hours / 10,
                  unlocked: hours >= 10,
                ),

                achievementCard(
                  title: "🥇 Productive Student",
                  description:
                      "Complete 20 activities.",
                  progress:
                      completed >= 20
                          ? 1
                          : completed / 20,
                  unlocked: completed >= 20,
                ),

                achievementCard(
                  title: "👑 Master Student",
                  description:
                      "Complete 50 activities.",
                  progress:
                      completed >= 50
                          ? 1
                          : completed / 50,
                  unlocked: completed >= 50,
                ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }  Widget statisticItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget achievementCard({
    required String title,
    required String description,
    required double progress,
    required bool unlocked,
  }) {
    final percent = (progress * 100).clamp(0, 100).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: unlocked
                  ? Colors.amber.shade100
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              unlocked
                  ? Icons.workspace_premium
                  : Icons.lock_outline,
              color: unlocked
                  ? Colors.orange
                  : Colors.grey,
              size: 32,
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 15),

                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0, 1),
                    minHeight: 9,
                    backgroundColor:
                        Colors.grey.shade300,
                    valueColor:
                        AlwaysStoppedAnimation(
                      unlocked
                          ? Colors.green
                          : Colors.blue,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [

                    Text(
                      "$percent%",
                      style: const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? Colors.green
                                .withOpacity(.15)
                            : Colors.orange
                                .withOpacity(.15),
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                      child: Text(
                        unlocked
                            ? "Unlocked"
                            : "Locked",
                        style: TextStyle(
                          color: unlocked
                              ? Colors.green
                              : Colors.orange,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}