import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/notification_model.dart';

// News
import '../features/news/models/news_model.dart';
import '../screens/admin/news/news_details_screen.dart';

// Events
import '../screens/admin/events/event_details_screen.dart';

import '../screens/admin/complaints/complaint_details_screen.dart';

class NotificationNavigationService {
  NotificationNavigationService._();

  static final NotificationNavigationService instance =
  NotificationNavigationService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> open(
      BuildContext context,
      NotificationModel notification,
      ) async {

    // ================= NEWS =================

    if (notification.type == "news") {
      final doc = await _firestore
          .collection("news")
          .doc(notification.referenceId)
          .get();

      if (!doc.exists) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("News not found."),
          ),
        );
        return;
      }

      final news = NewsModel.fromMap(doc.data()!);

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NewsDetailsScreen(
            news: news,
            showActions: false,
          ),
        ),
      );

      return;
    }

    // ================= EVENT =================

    if (notification.type == "event") {
      final doc = await _firestore
          .collection("city_events")
          .doc(notification.referenceId)
          .get();

      if (!doc.exists) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Event not found."),
          ),
        );
        return;
      }

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EventDetailsScreen(
            docId: doc.id,
            eventData: doc.data()!,
            showActions: false,
          ),
        ),
      );

      return;
    }
    // ================= COMPLAINT =================

    if (notification.type == "complaint") {
      final doc = await _firestore
          .collection("complaints")
          .doc(notification.referenceId)
          .get();

      if (!doc.exists) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Complaint not found."),
          ),
        );
        return;
      }

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ComplaintDetailsScreen(
            docId: doc.id,
            complaintData: doc.data()!,
            showActions: false,
          ),
        ),
      );

      return;
    }

    // ================= UNKNOWN =================

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Unsupported notification."),
      ),
    );
  }
}