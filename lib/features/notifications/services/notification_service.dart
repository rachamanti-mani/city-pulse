import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_collections.dart';
import '../../../core/constants/firestore_fields.dart';
import '../models/notification_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notificationRef =>
      _firestore.collection(FirestoreCollections.notifications);

  /// ------------------------------------------------------------
  /// Send Notification
  /// ------------------------------------------------------------
  Future<void> sendNotification(
      NotificationModel notification,
      ) async {
    await _notificationRef.doc(notification.id).set(
      notification.toMap(),
    );
  }

  /// ------------------------------------------------------------
  /// Real-time Notification Stream
  /// ------------------------------------------------------------
  Stream<List<NotificationModel>> notificationStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _notificationRef
        .where(
      FirestoreFields.userId,
      isEqualTo: user.uid,
    )
        .orderBy(
      FirestoreFields.createdAt,
      descending: true,
    )
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) => NotificationModel.fromMap(doc.data()),
      )
          .toList(),
    );
  }

  /// ------------------------------------------------------------
  /// Get Notifications (One Time)
  /// ------------------------------------------------------------
  Future<List<NotificationModel>> getNotifications() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return [];

    final snapshot = await _notificationRef
        .where(
      FirestoreFields.userId,
      isEqualTo: user.uid,
    )
        .orderBy(
      FirestoreFields.createdAt,
      descending: true,
    )
        .get();

    return snapshot.docs
        .map((doc) => NotificationModel.fromMap(doc.data()))
        .toList();
  }

  /// ------------------------------------------------------------
  /// Unread Notification Count
  /// ------------------------------------------------------------
  Future<int> unreadCount() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return 0;

    final snapshot = await _notificationRef
        .where(
      FirestoreFields.userId,
      isEqualTo: user.uid,
    )
        .where(
      FirestoreFields.isRead,
      isEqualTo: false,
    )
        .get();

    return snapshot.docs.length;
  }

  /// ------------------------------------------------------------
  /// Mark Notification as Read
  /// ------------------------------------------------------------
  Future<void> markAsRead(
      String notificationId,
      ) async {
    await _notificationRef.doc(notificationId).update({
      FirestoreFields.isRead: true,
    });
  }

  /// ------------------------------------------------------------
  /// Mark All Notifications as Read
  /// ------------------------------------------------------------
  Future<void> markAllAsRead() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final snapshot = await _notificationRef
        .where(
      FirestoreFields.userId,
      isEqualTo: user.uid,
    )
        .where(
      FirestoreFields.isRead,
      isEqualTo: false,
    )
        .get();

    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {
        FirestoreFields.isRead: true,
      });
    }

    await batch.commit();
  }

  /// ------------------------------------------------------------
  /// Delete Notification
  /// ------------------------------------------------------------
  Future<void> deleteNotification(
      String notificationId,
      ) async {
    await _notificationRef.doc(notificationId).delete();
  }

  /// ------------------------------------------------------------
  /// Delete All Read Notifications
  /// ------------------------------------------------------------
  Future<void> deleteAllReadNotifications() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final snapshot = await _notificationRef
        .where(
      FirestoreFields.userId,
      isEqualTo: user.uid,
    )
        .where(
      FirestoreFields.isRead,
      isEqualTo: true,
    )
        .get();

    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}