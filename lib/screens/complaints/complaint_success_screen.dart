import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/complaint.dart';
import 'complaint_form_screen.dart';
import 'complaint_history.dart';
import 'complaint_category_screen.dart';

class ComplaintSuccessScreen extends StatelessWidget {
  final Complaint complaint;

  const ComplaintSuccessScreen({
    super.key,
    required this.complaint,
  });

  String get _shareText => '''
City Pulse — Complaint submitted

Reference: ${complaint.id}
Category: ${complaint.category}
Title: ${complaint.title}
Location: ${complaint.location}
Status: ${complaint.status}
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Complaint Submitted"),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 88,
            ),
            const SizedBox(height: 24),
            const Text(
              "Thank you!",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Reference ID: ${complaint.id}",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Saved on this device. Share the ID if you contact your municipality.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 28),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow("Category", complaint.category),
                    const SizedBox(height: 12),
                    _detailRow("Title", complaint.title),
                    const SizedBox(height: 12),
                    _detailRow("Location", complaint.location),
                    const SizedBox(height: 12),
                    _detailRow("Status", complaint.status),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Share.share(_shareText),
                icon: const Icon(Icons.share),
                label: const Text("Share reference"),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ComplaintHistory(),
                    ),
                  );
                },
                child: const Text("View history"),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text("Back to home"),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ComplaintCategoryScreen(),
                  ),
                );
              },
              child: const Text("Report another issue"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
