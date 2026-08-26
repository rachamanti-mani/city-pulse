import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'event_card.dart';
import 'event_details_screen.dart';

import '../../../services/notification_service.dart';
import '../../../services/admin_settings_service.dart';
class PendingEventsScreen extends StatefulWidget {
  const PendingEventsScreen({super.key});

  @override
  State<PendingEventsScreen> createState() =>
      _PendingEventsScreenState();
}

class _PendingEventsScreenState
    extends State<PendingEventsScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> _updateStatus(
      String docId,
      String status,
      ) async {
    final normalizedStatus =
    status.toLowerCase();

    String rejectionReason =
        "Rejected by Admin";

    if (normalizedStatus == "rejected") {
      final requireReason =
      await AdminSettingsService.instance
          .getRequireRejectionReason();

      if (requireReason) {
        final controller =
        TextEditingController();

        final result =
        await showDialog<String>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Reject Event"),
              content: TextField(
                controller: controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Rejection Reason",
                  hintText:
                  "Enter the reason for rejection",
                  border: OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    final text =
                    controller.text.trim();

                    if (text.isEmpty) {
                      return;
                    }

                    Navigator.pop(
                      context,
                      text,
                    );
                  },
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child:
                  const Text("Reject"),
                ),
              ],
            );
          },
        );

        controller.dispose();

        if (result == null) {
          return;
        }

        rejectionReason = result;
      }
    }
    final doc = await _firestore
        .collection("city_events")
        .doc(docId)
        .get();

    final data = doc.data();

    if (data == null) return;

    // Always write the new canonical lowercase status.
    final updateData = <String, dynamic>{
      "status": normalizedStatus,
    };

    if (normalizedStatus == "rejected") {
      updateData["rejectionReason"] =
          rejectionReason;
    }

    await _firestore
        .collection("city_events")
        .doc(docId)
        .update(updateData);

    final settings = AdminSettingsService.instance;

    final notifyOnApproval =
    await settings.getNotifyOnApproval();

    final notifyOnRejection =
    await settings.getNotifyOnRejection();

    final shouldNotify =
    normalizedStatus == "approved"
        ? notifyOnApproval
        : notifyOnRejection;

    if (shouldNotify) {
      await NotificationService.instance.createNotification(
        userId: data["userId"],
        title: normalizedStatus == "approved"
            ? "Event Approved"
            : "Event Rejected",
        message: normalizedStatus == "approved"
            ? "Your event '${data["title"]}' has been approved by the City Pulse administration."
            : "Your event '${data["title"]}' was rejected.\nReason: $rejectionReason",
        type: "event",
        category: "approval",
        priority: normalizedStatus == "approved"
            ? "medium"
            : "high",
        route: "/my-events",
        referenceId: docId,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status.toLowerCase() == "approved"
              ? "Event Approved"
              : "Event Rejected",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pending Events"),
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _firestore
            .collection("city_events")
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Unable to load events.\n${snapshot.error}",
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text("No Pending Events"),
            );
          }

          // ======================================================
          // IMPORTANT
          //
          // Do NOT use a Firestore equality query here.
          //
          // We normalize the status locally so:
          //
          // pending
          // Pending
          // PENDING
          //
          // are all treated as pending.
          // ======================================================

          final events = snapshot.data!.docs.where((doc) {
            final data = doc.data();

            final status =
            data["status"]?.toString().trim().toLowerCase();

            return status == "pending";
          }).toList();

          if (events.isEmpty) {
            return const Center(
              child: Text(
                "No Pending Events",
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,

            itemBuilder: (context, index) {
              final doc = events[index];

              final data = doc.data();

              return EventCard(
                docId: doc.id,
                eventData: data,

                onView: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EventDetailsScreen(
                        docId: doc.id,
                        eventData: data,
                      ),
                    ),
                  );
                },

                onApprove: () {
                  _updateStatus(
                    doc.id,
                    "approved",
                  );
                },

                onReject: () {
                  _updateStatus(
                    doc.id,
                    "rejected",
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}