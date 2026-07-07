import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/study_activity.dart';
import '../models/reminder_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =========================
  // SAFE UID
  // =========================
  String? get uid => _auth.currentUser?.uid;

  // =====================================================
  // 📘 ACTIVITY
  // =====================================================

  Future<void> addActivity({
    required String subject,
    required String title,
    required int duration,
    required String notes,
  }) async {
    if (uid == null) return;

    final docRef = _db.collection('activities').doc();

    await docRef.set({
      'id': docRef.id,
      'userId': uid,
      'subject': subject,
      'title': title,
      'duration': duration,
      'notes': notes,
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<StudyActivity>> getActivities() {
    if (uid == null) return const Stream.empty();

    return _db
        .collection('activities')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return StudyActivity.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> updateActivity(String id, bool value) async {
    await _db.collection('activities').doc(id).update({
      'completed': value,
    });
  }

  Future<void> deleteActivity(String id) async {
    await _db.collection('activities').doc(id).delete();
  }

  // =====================================================
  // 🔔 REMINDER
  // =====================================================

  Future<void> addReminder({
    required String title,
    required String time,
  }) async {
    if (uid == null) return;

    final docRef = _db.collection('reminders').doc();

    await docRef.set({
      'id': docRef.id,
      'userId': uid,
      'title': title,
      'time': time,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ReminderModel>> getReminders() {
    if (uid == null) return const Stream.empty();

    return _db
        .collection('reminders')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ReminderModel.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> toggleReminder(String id, bool value) async {
    await _db.collection('reminders').doc(id).update({
      'active': value,
    });
  }

  Future<void> deleteReminder(String id) async {
    await _db.collection('reminders').doc(id).delete();
  }

  // =====================================================
  // 🔥 REALTIME COUNT
  // =====================================================

  Stream<int> getActiveReminderCount() {
    if (uid == null) return const Stream.empty();

    return _db
        .collection('reminders')
        .where('userId', isEqualTo: uid)
        .where('active', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}