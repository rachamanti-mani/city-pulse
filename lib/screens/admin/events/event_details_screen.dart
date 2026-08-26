import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventDetailsScreen extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> eventData;
  final bool showActions;

  const EventDetailsScreen({
    super.key,
    required this.docId,
    required this.eventData,
    this.showActions = true,
  });

  Future<void> _updateStatus(
      BuildContext context,
      String status,
      ) async {
    await FirebaseFirestore.instance
        .collection("city_events")
        .doc(docId)
        .update({
      "status": status,
    });

    if (!context.mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
        status == "approved" ? Colors.green : Colors.red,
        content: Text(
          status == "approved"
              ? "✅ Event Approved"
              : "❌ Event Rejected",
        ),
      ),
    );
  }

  Widget infoCard(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.blue,
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Timestamp? timestamp =
    eventData["timestamp"] as Timestamp?;

    final postedTime = timestamp == null
        ? "Unknown"
        : DateFormat(
      "dd MMM yyyy, hh:mm a",
    ).format(timestamp.toDate());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Event Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              eventData["title"] ?? "",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            infoCard(
              Icons.description,
              "Description",
              eventData["description"] ?? "",
            ),

            infoCard(
              Icons.location_on,
              "Location",
              eventData["location"] ?? "",
            ),

            infoCard(
              Icons.favorite,
              "Likes",
              "${eventData["likes"] ?? 0}",
            ),

            infoCard(
              Icons.schedule,
              "Posted On",
              postedTime,
            ),

            if (showActions) ...[
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text("Approve"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(55),
                  ),
                  onPressed: () {
                    _updateStatus(
                      context,
                      "approved",
                    );
                  },
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.close),
                  label: const Text("Reject"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(55),
                  ),
                  onPressed: () {
                    _updateStatus(
                      context,
                      "rejected",
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}