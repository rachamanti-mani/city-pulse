import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'complaint_card.dart';
import 'complaint_details_screen.dart';

class ComplaintManagementScreen extends StatelessWidget {
  const ComplaintManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Complaint Management"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("complaints")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Complaints",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final complaints = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: complaints.length,
            itemBuilder: (context, index) {

              final doc = complaints[index];

              final data =
              doc.data() as Map<String, dynamic>;

              return ComplaintCard(
                docId: doc.id,
                complaintData: data,

                onView: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ComplaintDetailsScreen(
                            docId: doc.id,
                            complaintData: data,
                          ),
                    ),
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