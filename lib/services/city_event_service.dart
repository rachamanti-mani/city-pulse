import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/city_event.dart';

class CityEventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<CityEvent>> getLatestEvents() async {
    final snapshot = await _firestore
        .collection('city_events')
        .where('status', isEqualTo: 'approved')
        .orderBy('timestamp', descending: true)
        .limit(2)
        .get();
    print("Latest Events Count: ${snapshot.docs.length}");

    for (final doc in snapshot.docs) {
      print(doc.data());
    }

    return snapshot.docs
        .map((doc) => CityEvent.fromFirestore(doc))
        .toList();
  }

  Future<List<CityEvent>> getAllEvents() async {
    final snapshot = await _firestore
        .collection('city_events')
        .where('status', isEqualTo: 'approved')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => CityEvent.fromFirestore(doc))
        .toList();
  }
  Stream<List<CityEvent>> getLatestEventsStream() {
    return _firestore
        .collection('city_events')
        .where('status', isEqualTo: 'approved')
        .orderBy('timestamp', descending: true)
        .limit(4)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs
          .map((doc) => CityEvent.fromFirestore(doc))
          .toList();
    });
  }
}