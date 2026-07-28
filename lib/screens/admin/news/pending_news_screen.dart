import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PendingNewsScreen extends StatefulWidget {
  const PendingNewsScreen({super.key});

  @override
  State<PendingNewsScreen> createState() => _PendingNewsScreenState();
}

class _PendingNewsScreenState extends State<PendingNewsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _updateStatus(
      String docId,
      String status,
      ) async {
    await _firestore
        .collection('city_news')
        .doc(docId)
        .update({
      'status': status,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == "approved"
              ? "News Approved"
              : "News Rejected",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pending News"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('city_news')
            .where('status', isEqualTo: 'pending')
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
                "No Pending News",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final news = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: news.length,
            itemBuilder: (context, index) {

              final doc = news[index];

              final data =
              doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 18),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                        data['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        data['description'] ?? '',
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [

                          const Icon(
                            Icons.location_on,
                            color: Colors.red,
                          ),

                          const SizedBox(width: 4),

                          Expanded(
                            child: Text(
                              data['location'] ??
                                  "Unknown",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: [

                          Expanded(
                            child: ElevatedButton.icon(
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
                            child: ElevatedButton.icon(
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