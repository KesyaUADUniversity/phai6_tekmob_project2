import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/study_activity.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===========================
  // GET ALL ACTIVITIES (Realtime)
  // ===========================
  Stream<List<StudyActivity>> getActivities() {
    return _db.collection('activities').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return StudyActivity.fromFirestore(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // ===========================
  // ADD ACTIVITY
  // ===========================
  Future<void> addActivity({
    required String subject,
    required String title,
    required int duration,
    required String notes,
  }) async {
    await _db.collection('activities').add({
      "subject": subject,
      "title": title,
      "duration": duration,
      "notes": notes,
      "completed": false,
      "createdAt": Timestamp.now(),
    });
  }

  // ===========================
  // COMPLETE / UNCOMPLETE
  // ===========================
  Future<void> toggleCompleted(
      String id,
      bool value,
      ) async {
    await _db.collection('activities').doc(id).update({
      "completed": value,
    });
  }

  // ===========================
  // DELETE
  // ===========================
  Future<void> deleteActivity(String id) async {
    await _db.collection('activities').doc(id).delete();
  }
}