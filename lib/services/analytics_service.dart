import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===============================
  // Dashboard Statistics
  // ===============================

  Future<int> getTotalUsers() async {
    final snapshot = await _firestore.collection("users").get();
    return snapshot.docs.length;
  }

  // ===============================
  // NEWS
  // ===============================

  Future<int> getApprovedNews() async {
    final snapshot = await _firestore
        .collection("news")
        .where("status", isEqualTo: "Approved")
        .get();

    return snapshot.docs.length;
  }

  Future<int> getPendingNews() async {
    final snapshot = await _firestore
        .collection("news")
        .where("status", isEqualTo: "Pending")
        .get();

    return snapshot.docs.length;
  }

  // ===============================
  // EVENTS
  // ===============================

  Future<int> getApprovedEvents() async {
    final snapshot = await _firestore
        .collection("city_events")
        .get();

    int count = 0;

    for (final doc in snapshot.docs) {
      final status =
      doc.data()["status"]?.toString().trim().toLowerCase();

      if (status == "approved") {
        count++;
      }
    }

    return count;
  }

  Future<int> getPendingEvents() async {
    final snapshot = await _firestore
        .collection("city_events")
        .get();

    int count = 0;

    for (final doc in snapshot.docs) {
      final status =
      doc.data()["status"]?.toString().trim().toLowerCase();

      if (status == "pending") {
        count++;
      }
    }

    return count;
  }

  // ===============================
  // COMPLAINTS
  // ===============================

  Future<int> getTotalComplaints() async {
    final snapshot = await _firestore
        .collection("complaints")
        .get();

    return snapshot.docs.length;
  }

  Future<int> getPendingComplaints() async {
    final snapshot = await _firestore
        .collection("complaints")
        .where("status", isEqualTo: "Submitted")
        .get();

    return snapshot.docs.length;
  }

  Future<int> getInProgressComplaints() async {
    final snapshot = await _firestore
        .collection("complaints")
        .where("status", isEqualTo: "In Progress")
        .get();

    return snapshot.docs.length;
  }

  Future<int> getResolvedComplaints() async {
    final snapshot = await _firestore
        .collection("complaints")
        .where("status", isEqualTo: "Resolved")
        .get();

    return snapshot.docs.length;
  }

  // ===============================
  // RECENT ACTIVITY
  // ===============================

  Future<Map<String, dynamic>?> getLatestNews() async {
    final snapshot = await _firestore
        .collection("news")
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return {
      "docId": snapshot.docs.first.id,
      ...snapshot.docs.first.data(),
    };
  }

  Future<Map<String, dynamic>?> getLatestEvent() async {
    final snapshot = await _firestore
        .collection("city_events")
        .orderBy("timestamp", descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return {
      "docId": snapshot.docs.first.id,
      ...snapshot.docs.first.data(),
    };
  }

  Future<Map<String, dynamic>?> getLatestComplaint() async {
    final snapshot = await _firestore
        .collection("complaints")
        .orderBy("timestamp", descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return {
      "docId": snapshot.docs.first.id,
      ...snapshot.docs.first.data(),
    };
  }

  Future<Map<String, dynamic>?> getLatestUser() async {
    final snapshot = await _firestore
        .collection("users")
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return {
      "docId": snapshot.docs.first.id,
      ...snapshot.docs.first.data(),
    };
  }

  Future<Map<String, int>> getComplaintCategoryStats() async {
    final snapshot =
    await _firestore.collection("complaints").get();

    final Map<String, int> stats = {};

    for (final doc in snapshot.docs) {
      final category =
      (doc["category"] ?? "Others").toString().trim();

      stats[category] = (stats[category] ?? 0) + 1;
    }

    return stats;
  }
}