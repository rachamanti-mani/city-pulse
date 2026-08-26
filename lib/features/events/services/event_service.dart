import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_collections.dart';
import '../models/event_model.dart';
import '../models/event_status.dart';

class EventService {
  EventService._();

  static final EventService instance = EventService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _eventRef =>
      _firestore.collection(FirestoreCollections.events);

  // ============================================================
  // Create Event
  // ============================================================

  Future<void> createEvent(EventModel event) async {
    await _eventRef.doc(event.id).set(event.toMap());
  }

  // ============================================================
  // Approved Events
  // ============================================================

  Stream<List<EventModel>> approvedEventsStream() {
    return _eventRef
        .where('status', isEqualTo: EventStatus.approved.value)
        .orderBy('eventDateTime')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data()))
          .toList(),
    );
  }

  // ============================================================
  // Pending Events (Admin)
  // ============================================================

  Stream<List<EventModel>> pendingEventsStream() {
    return _eventRef
        .where('status', isEqualTo: EventStatus.pending.value)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data()))
          .toList(),
    );
  }

  // ============================================================
  // My Events
  // ============================================================

  Stream<List<EventModel>> myEventsStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _eventRef
        .where('organizerId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data()))
          .toList(),
    );
  }

  // ============================================================
  // Approve Event
  // ============================================================

  Future<void> approveEvent({
    required String eventId,
    required String adminId,
  }) async {
    await _eventRef.doc(eventId).update({
      'status': EventStatus.approved.value,
      'approvedAt': Timestamp.now(),
      'approvedBy': adminId,
    });
  }

  // ============================================================
  // Reject Event
  // ============================================================

  Future<void> rejectEvent({
    required String eventId,
    required String adminId,
    required String reason,
  }) async {
    await _eventRef.doc(eventId).update({
      'status': EventStatus.rejected.value,
      'approvedAt': Timestamp.now(),
      'approvedBy': adminId,
      'rejectionReason': reason,
    });
  }
}