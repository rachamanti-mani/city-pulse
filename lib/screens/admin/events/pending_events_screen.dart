import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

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

    await _firestore
        .collection('city_events')
        .doc(docId)
        .update({
      "status": status,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == "approved"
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
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection("city_events")
            .where(
          "status",
          isEqualTo: "pending",
        )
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
                "No Pending Events",
              ),
            );
          }

          final events = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {

              final doc = events[index];

              final data =
              doc.data() as Map<String, dynamic>;

              return Card(
                margin:
                const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding:
                  const EdgeInsets.all(16),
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

                      const SizedBox(height: 8),

                      Text(
                        data["description"] ??
                            "",
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [

                          const Icon(
                            Icons.location_on,
                            color: Colors.red,
                          ),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              data["location"] ??
                                  "",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [

                          Expanded(
                            child:
                            ElevatedButton.icon(
                              onPressed: () {
                                _updateStatus(
                                  doc.id,
                                  "approved",
                                );
                              },
                              icon: const Icon(
                                Icons.check,
                              ),
                              label: const Text(
                                "Approve",
                              ),
                              style:
                              ElevatedButton.styleFrom(
                                backgroundColor:
                                Colors.green,
                                foregroundColor:
                                Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child:
                            ElevatedButton.icon(
                              onPressed: () {
                                _updateStatus(
                                  doc.id,
                                  "rejected",
                                );
                              },
                              icon: const Icon(
                                Icons.close,
                              ),
                              label: const Text(
                                "Reject",
                              ),
                              style:
                              ElevatedButton.styleFrom(
                                backgroundColor:
                                Colors.red,
                                foregroundColor:
                                Colors.white,
                              ),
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