import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/goal_model.dart';
import '../services/goal_service.dart';

class WeeklyGoalPage extends StatefulWidget {
  const WeeklyGoalPage({super.key});

  @override
  State<WeeklyGoalPage> createState() => _WeeklyGoalPageState();
}

class _WeeklyGoalPageState extends State<WeeklyGoalPage> {
  final GoalService goalService = GoalService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Weekly Goal",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff2563EB),
        onPressed: showGoalDialog,
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<List<GoalModel>>(
        stream: goalService.getGoals(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada Weekly Goal",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final goals = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: goals.length,
            itemBuilder: (context, index) {
              return goalCard(goals[index]);
            },
          );
        },
      ),
    );
  }

  // ===================== CARD =====================
  Widget goalCard(GoalModel goal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton(
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: "delete",
                    child: Text("Delete"),
                  ),
                ],
                onSelected: (value) {
                  if (value == "delete") {
                    goalService.deleteGoal(goal.id);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          LinearProgressIndicator(
            value: goal.progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(30),
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${goal.currentHours} / ${goal.targetHours} Jam",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: goal.completed ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  goal.completed ? "Completed" : "On Progress",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            "Deadline : ${DateFormat('dd MMM yyyy').format(goal.deadline)}",
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ===================== DIALOG =====================
  void showGoalDialog() {
    final titleController = TextEditingController();
    final targetController = TextEditingController();

    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Weekly Goal"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration:
                    const InputDecoration(labelText: "Judul Goal"),
              ),
              TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Target Jam"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {
                    selectedDate = picked;
                  }
                },
                child: const Text("Pilih Deadline"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                goalService.addGoal(
                  title: titleController.text,
                  targetHours: int.parse(targetController.text),
                  deadline: selectedDate,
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
}