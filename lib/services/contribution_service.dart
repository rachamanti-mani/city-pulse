import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/contribution.dart';

class ContributionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<Contribution>> getMyContributions() async {
    final user = _auth.currentUser;

    if (user == null) {
      return [];
    }

    final uid = user.uid;

    final Map<String, Contribution> uniqueContributions = {};

    // ============================================================
    // NEWS
    // IMPORTANT:
    // Analytics uses "news", so My Contributions must also use
    // "news", NOT "city_news".
    //
    // Supports:
    // userId
    // reporterId
    //
    // Date:
    // createdAt
    // timestamp
    // ============================================================

    final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>
    newsDocuments = {};

    try {
      final snapshot = await _firestore
          .collection('news')
          .where('reporterId', isEqualTo: uid)
          .get();

      for (final doc in snapshot.docs) {
        newsDocuments[doc.id] = doc;
      }
    } catch (e) {
      print('News reporterId query error: $e');
    }

    try {
      final snapshot = await _firestore
          .collection('news')
          .where('userId', isEqualTo: uid)
          .get();

      for (final doc in snapshot.docs) {
        newsDocuments[doc.id] = doc;
      }
    } catch (e) {
      print('News userId query error: $e');
    }

    for (final doc in newsDocuments.values) {
      final data = doc.data();

      final status =
          (data['status']?.toString().trim().toLowerCase()) ?? 'pending';

      final date = _getDate(
        data['createdAt'],
        data['timestamp'],
      );

      if (date == null) {
        continue;
      }

      uniqueContributions[doc.id] = Contribution(
        id: doc.id,
        title: data['title']?.toString().trim().isNotEmpty == true
            ? data['title'].toString()
            : 'Untitled News',
        type: 'News',
        status: status,
        date: date,
        rejectionReason:
        data['rejectionReason']?.toString(),
      );
    }

    // ============================================================
    // EVENTS
    // ============================================================

    final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>
    eventDocuments = {};

    try {
      final snapshot = await _firestore
          .collection('city_events')
          .where('userId', isEqualTo: uid)
          .get();

      for (final doc in snapshot.docs) {
        eventDocuments[doc.id] = doc;
      }
    } catch (e) {
      print('Event userId query error: $e');
    }

    // Also support reporterId if an older Event uses it.
    try {
      final snapshot = await _firestore
          .collection('city_events')
          .where('reporterId', isEqualTo: uid)
          .get();

      for (final doc in snapshot.docs) {
        eventDocuments[doc.id] = doc;
      }
    } catch (e) {
      print('Event reporterId query error: $e');
    }

    for (final doc in eventDocuments.values) {
      final data = doc.data();

      final status =
          (data['status']?.toString().trim().toLowerCase()) ?? 'pending';

      final date = _getDate(
        data['timestamp'],
        data['createdAt'],
      );

      if (date == null) {
        continue;
      }

      uniqueContributions[doc.id] = Contribution(
        id: doc.id,
        title: data['title']?.toString().trim().isNotEmpty == true
            ? data['title'].toString()
            : 'Untitled Event',
        type: 'Event',
        status: status,
        date: date,
        rejectionReason:
            data['rejectionReason']?.toString(),
      );
    }

    // ============================================================
    // COMPLAINTS
    //
    // Supports userId/reporterId and timestamp/createdAt.
    // ============================================================

    final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>
    complaintDocuments = {};

    try {
      final snapshot = await _firestore
          .collection('complaints')
          .where('userId', isEqualTo: uid)
          .get();

      for (final doc in snapshot.docs) {
        complaintDocuments[doc.id] = doc;
      }
    } catch (e) {
      print('Complaint userId query error: $e');
    }

    try {
      final snapshot = await _firestore
          .collection('complaints')
          .where('reporterId', isEqualTo: uid)
          .get();

      for (final doc in snapshot.docs) {
        complaintDocuments[doc.id] = doc;
      }
    } catch (e) {
      print('Complaint reporterId query error: $e');
    }

    for (final doc in complaintDocuments.values) {
      final data = doc.data();

      final status =
          (data['status']?.toString().trim().toLowerCase()) ?? 'submitted';

      final date = _getDate(
        data['timestamp'],
        data['createdAt'],
      );

      if (date == null) {
        continue;
      }

      final category = data['category']?.toString().trim();

      final title = data['title']?.toString().trim().isNotEmpty == true
          ? data['title'].toString()
          : (category != null && category.isNotEmpty
          ? category
          : 'Citizen Complaint');

      uniqueContributions[doc.id] = Contribution(
        id: doc.id,
        title: title,
        type: 'Complaint',
        status: status,
        date: date,
      );
    }

    // ============================================================
    // SORT
    // ============================================================

    final contributions = uniqueContributions.values.toList();

    contributions.sort(
          (a, b) => b.date.compareTo(a.date),
    );

    print('====================================');
    print('MY CONTRIBUTIONS');
    print('USER: $uid');
    print('TOTAL: ${contributions.length}');

    for (final item in contributions) {
      print(
        '${item.type} | '
            '${item.title} | '
            '${item.status} | '
            '${item.date}',
      );
    }

    print('====================================');

    return contributions;
  }

  // ============================================================
  // DATE HELPER
  // ============================================================

  DateTime? _getDate(
      dynamic first,
      dynamic second,
      ) {
    if (first is Timestamp) {
      return first.toDate();
    }

    if (first is DateTime) {
      return first;
    }

    if (second is Timestamp) {
      return second.toDate();
    }

    if (second is DateTime) {
      return second;
    }

    return null;
  }
  Future<void> deleteMyPendingContribution(
      Contribution contribution,
      ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User not logged in');
    }

    final status = contribution.status.toLowerCase();
    final type = contribution.type.toLowerCase();

    if (status != 'pending') {
      throw Exception('Only pending contributions can be deleted');
    }

    if (type == 'news') {
      final docRef = _firestore
          .collection('news')
          .doc(contribution.id);

      final doc = await docRef.get();

      if (!doc.exists) {
        throw Exception('News contribution not found');
      }

      final data = doc.data();

      final ownerId =
          data?['userId']?.toString() ??
              data?['reporterId']?.toString();

      if (ownerId != user.uid) {
        throw Exception('You can only delete your own contribution');
      }

      await docRef.delete();
    } else if (type == 'event') {
      final docRef = _firestore
          .collection('city_events')
          .doc(contribution.id);

      final doc = await docRef.get();

      if (!doc.exists) {
        throw Exception('Event contribution not found');
      }

      final data = doc.data();

      final ownerId =
          data?['userId']?.toString() ??
              data?['reporterId']?.toString();

      if (ownerId != user.uid) {
        throw Exception('You can only delete your own contribution');
      }

      await docRef.delete();
    } else {
      throw Exception(
        'This type of contribution cannot be deleted here',
      );
    }
  }
}