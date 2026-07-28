import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/contribution.dart';

class ContributionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<Contribution>> getMyContributions() async {
    final uid = _auth.currentUser!.uid;

    List<Contribution> contributions = [];

    // ================= NEWS =================

    final newsSnapshot = await _firestore
        .collection('city_news')
        .where('userId', isEqualTo: uid)
        .get();

    for (var doc in newsSnapshot.docs) {
      final data = doc.data();

      contributions.add(
        Contribution(
          id: doc.id,
          title: data['title'] ?? '',
          type: 'News',
          status: data['status'] ?? 'Pending',
          date: (data['timestamp'] as Timestamp).toDate(),
        ),
      );
    }

    // ================= EVENTS =================

    final eventSnapshot = await _firestore
        .collection('city_events')
        .where('userId', isEqualTo: uid)
        .get();

    for (var doc in eventSnapshot.docs) {
      final data = doc.data();

      contributions.add(
        Contribution(
          id: doc.id,
          title: data['title'] ?? '',
          type: 'Event',
          status: data['status'] ?? 'Pending',
          date: (data['timestamp'] as Timestamp).toDate(),
        ),
      );
    }

    // Sort latest first
    contributions.sort(
          (a, b) => b.date.compareTo(a.date),
    );

    return contributions;
  }
}