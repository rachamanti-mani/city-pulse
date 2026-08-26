import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyComplaintsScreen extends StatelessWidget {
  const MyComplaintsScreen({super.key});

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "resolved":
        return Colors.green;

      case "in_progress":
        return Colors.orange;

      default:
        return Colors.red;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "resolved":
        return Icons.check_circle;

      case "in_progress":
        return Icons.timelapse;

      default:
        return Icons.pending_actions;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Complaints"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("complaints")
            .where("userId", isEqualTo: uid)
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
                "No Complaints Submitted",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final complaints = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: complaints.length,
            itemBuilder: (context, index) {

              final data = complaints[index].data()
              as Map<String, dynamic>;

              final status =
              (data["status"] ?? "pending").toString();

              return Card(
                margin:
                const EdgeInsets.only(bottom: 18),
                child: Padding(
                  padding:
                  const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                        data["title"] ?? "",
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        data["description"] ?? "",
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [

                          Chip(
                            avatar: Icon(
                              getStatusIcon(status),
                              color: Colors.white,
                              size: 18,
                            ),
                            backgroundColor:
                            getStatusColor(status),
                            label: Text(
                              status.toUpperCase(),
                              style:
                              const TextStyle(
                                color: Colors.white,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),

                          const Spacer(),

                          Text(
                            data["category"] ?? "",
                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [

                          const Icon(
                            Icons.location_on,
                            color: Colors.red,
                          ),

                          const SizedBox(width: 5),

                          Expanded(
                            child: Text(
                              data["location"] ?? "",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}