import 'package:flutter/material.dart';

class ComplaintCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> complaintData;
  final VoidCallback onView;

  const ComplaintCard({
    super.key,
    required this.docId,
    required this.complaintData,
    required this.onView,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case "Resolved":
        return Colors.green;

      case "In Progress":
        return Colors.orange;

      case "Rejected":
        return Colors.red;

      case "Submitted":
      default:
        return Colors.blue;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "Resolved":
        return Icons.check_circle;

      case "In Progress":
        return Icons.build;

      case "Rejected":
        return Icons.cancel;

      case "Submitted":
      default:
        return Icons.pending_actions;
    }
  }

  @override
  Widget build(BuildContext context) {

    final status =
    (complaintData["status"] ?? "Submitted").toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              complaintData["title"] ?? "",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              complaintData["description"] ?? "",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                const Icon(
                  Icons.location_on,
                  color: Colors.red,
                ),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    complaintData["location"] ?? "",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              children: [

                Chip(
                  label: Text(
                    complaintData["category"] ?? "",
                  ),
                ),

                Chip(
                  label: Text(
                    complaintData["priority"] ?? "",
                  ),
                ),

                Chip(
                  avatar: Icon(
                    getStatusIcon(status),
                    color: Colors.white,
                    size: 18,
                  ),
                  backgroundColor: getStatusColor(status),
                  label: Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.visibility),
                label: const Text("View Details"),
                onPressed: onView,
              ),
            ),
          ],
        ),
      ),
    );
  }
}