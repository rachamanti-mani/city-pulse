import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= CREATE NOTIFICATION =================

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    required String category,
    required String priority,
    required String route,
    required String referenceId,
    String sender = "City Pulse",
  }) async {
    try {
      print("========== Notification ==========");
      print("User ID: $userId");

      final doc = await _firestore
          .collection("users")
          .doc(userId)
          .collection("notifications")
          .add({
        "title": title,
        "message": message,
        "type": type,
        "category": category,
        "priority": priority,
        "route": route,
        "referenceId": referenceId,
        "sender": sender,
        "isRead": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      print("Notification Created");
      print("Document ID: ${doc.id}");
      print("==============================");
    } catch (e, stack) {
      print("Notification Error");
      print(e);
      print(stack);
    }
  }

  Future<void> deleteWelcomeNotifications(String userId) async {
    final snapshot = await _firestore
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .where("title", isEqualTo: "Welcome")
        .get();

    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }


  // ================= RECENT NOTIFICATIONS =================

  Stream<List<NotificationModel>> getRecentNotifications(
      String userId,
      ) {
    return _firestore
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .orderBy("createdAt", descending: true)
        .limit(20)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) =>
            NotificationModel.fromMap(doc.id, doc.data()),
      )
          .toList(),
    );
  }

  // ================= NOTIFICATION HISTORY =================

  Stream<List<NotificationModel>> getNotificationHistory(
      String userId,
      ) {
    return _firestore
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) =>
            NotificationModel.fromMap(doc.id, doc.data()),
      )
          .toList(),
    );
  }

  // ================= UNREAD COUNT =================

  Stream<int> getUnreadCount(String userId) {
    return _firestore
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .where("isRead", isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.where((doc) {
        return doc.data()["title"] != "Welcome";
      }).length;
    });
  }

  // ================= MARK AS READ =================

  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  }) async {
    await _firestore
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .doc(notificationId)
        .update({
      "isRead": true,
    });
  }

  // ================= MARK ALL AS READ =================

  Future<void> markAllAsRead(String userId) async {
    final snapshot = await _firestore
        .collection("users")
        .doc(userId)
        .collection("notifications")
        .where("isRead", isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {
        "isRead": true,
      });
    }

    await batch.commit();
  }
}