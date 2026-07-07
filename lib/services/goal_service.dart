import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/goal_model.dart';

class GoalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  // ============================
  // STREAM GOALS (REALTIME)
  // ============================
  Stream<List<GoalModel>> getGoals() {
    if (uid == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return GoalModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // ============================
  // ADD GOAL
  // ============================
  Future<void> addGoal({
    required String title,
    required int targetHours,
    required DateTime deadline,
  }) async {
    if (uid == null) return;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .add({
      "title": title,
      "targetHours": targetHours,
      "currentHours": 0,
      "deadline": deadline.toIso8601String(),
      "completed": false,
      "createdAt": Timestamp.now(),
    });
  }

  // ============================
  // UPDATE GOAL
  // ============================
  Future<void> updateGoal({
    required String id,
    required String title,
    required int targetHours,
    required DateTime deadline,
  }) async {
    if (uid == null) return;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .doc(id)
        .update({
      "title": title,
      "targetHours": targetHours,
      "deadline": deadline.toIso8601String(),
    });
  }

  // ============================
  // DELETE GOAL
  // ============================
  Future<void> deleteGoal(String id) async {
    if (uid == null) return;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .doc(id)
        .delete();
  }

  // ============================
  // UPDATE HOURS
  // ============================
  Future<void> updateHours({
    required String id,
    required int currentHours,
    required int targetHours,
  }) async {
    if (uid == null) return;

    final completed = currentHours >= targetHours;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .doc(id)
        .update({
      "currentHours": currentHours,
      "completed": completed,
    });
  }

  // ============================
  // AUTO ADD HOURS (FROM ACTIVITY)
  // ============================
  Future<void> addStudyHours({
    required String id,
    required int hours,
  }) async {
    if (uid == null) return;

    final ref = _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .doc(id);

    final doc = await ref.get();

    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>;

    int current = (data["currentHours"] ?? 0);
    int target = (data["targetHours"] ?? 0);

    current += hours;

    await ref.update({
      "currentHours": current,
      "completed": current >= target,
    });
  }

  // ============================
  // 🔥 FIX YANG KAMU BUTUHKAN
  // ============================
  Future<String?> findGoalIdByTitle(String title) async {
    if (uid == null) return null;

    final snapshot = await _firestore
        .collection("users")
        .doc(uid)
        .collection("weekly_goal")
        .where("title", isEqualTo: title)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return snapshot.docs.first.id;
  }
}