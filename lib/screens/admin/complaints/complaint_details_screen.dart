import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../services/notification_service.dart';

class ComplaintDetailsScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> complaintData;
  final bool showActions;

  const ComplaintDetailsScreen({
    super.key,
    required this.docId,
    required this.complaintData,
    this.showActions = true,
  });

  @override
  State<ComplaintDetailsScreen> createState() =>
      _ComplaintDetailsScreenState();
}

class _ComplaintDetailsScreenState
    extends State<ComplaintDetailsScreen> {

  late String selectedStatus;

  final List<String> statuses = [
    "Submitted",
    "Accepted",
    "In Progress",
    "Resolved",
    "Rejected",
  ];

  @override
  void initState() {
    super.initState();

    selectedStatus =
        (widget.complaintData["status"] ?? "Submitted").toString();

    if (selectedStatus == "resolved") {
      selectedStatus = "Resolved";
    } else if (selectedStatus == "in_progress") {
      selectedStatus = "In Progress";
    } else if (selectedStatus == "pending") {
      selectedStatus = "Submitted";
    } else if (selectedStatus == "accepted") {
      selectedStatus = "Accepted";
    } else if (selectedStatus == "rejected") {
      selectedStatus = "Rejected";
    }
  }

  Future<void> updateStatus() async {
    await FirebaseFirestore.instance
        .collection("complaints")
        .doc(widget.docId)
        .update({
      "status": selectedStatus,
    });

    final userId = widget.complaintData["userId"];

    String title = "";
    String message = "";
    String priority = "medium";

    switch (selectedStatus) {
      case "Submitted":
        title = "Complaint Submitted";
        message =
        "Your complaint has been submitted successfully. Our team will review it shortly.";
        priority = "low";
        break;

      case "Accepted":
        title = "Complaint Accepted";
        message =
        "Your complaint has been accepted by the City Pulse administration.";
        priority = "medium";
        break;

      case "In Progress":
        title = "Complaint In Progress";
        message =
        "Work has started on your complaint. We'll keep you updated.";
        priority = "medium";
        break;

      case "Resolved":
        title = "Complaint Resolved";
        message =
        "Your complaint has been resolved. Thank you for helping improve the city.";
        priority = "high";
        break;

      case "Rejected":
        title = "Complaint Rejected";
        message =
        "Your complaint could not be processed. Please review it and submit again if necessary.";
        priority = "high";
        break;
    }

    await NotificationService.instance.createNotification(
      userId: userId,
      title: title,
      message: message,
      type: "complaint",
      category: "status",
      priority: priority,
      route: "/my-complaints",
      referenceId: widget.docId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Complaint status updated"),
      ),
    );

    Navigator.pop(context);
  }

  Widget infoTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Complaint Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            infoTile(
              Icons.report,
              "Title",
              widget.complaintData["title"] ?? "",
            ),

            infoTile(
              Icons.description,
              "Description",
              widget.complaintData["description"] ?? "",
            ),

            infoTile(
              Icons.category,
              "Category",
              widget.complaintData["category"] ?? "",
            ),

            infoTile(
              Icons.location_on,
              "Location",
              widget.complaintData["location"] ?? "",
            ),

            infoTile(
              Icons.priority_high,
              "Priority",
              widget.complaintData["priority"] ?? "",
            ),

            const SizedBox(height: 25),

            if (widget.showActions) ...[
              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                decoration: const InputDecoration(
                  labelText: "Complaint Status",
                  border: OutlineInputBorder(),
                ),
                items: statuses.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    selectedStatus = value;
                  });
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text("Save Status"),
                  onPressed: updateStatus,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}