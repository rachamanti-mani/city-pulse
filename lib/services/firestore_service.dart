import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/complaint.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = "complaints";

  Future<void> addComplaint(Complaint complaint) async {
    await _firestore
        .collection(_collection)
        .doc(complaint.id)
        .set(complaint.toJson());
  }

  Future<List<Complaint>> getComplaints() async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Complaint.fromJson(doc.data()))
        .toList();
  }

  Future<void> deleteComplaint(String id) async {
    await _firestore
        .collection(_collection)
        .doc(id)
        .delete();
  }

  Future<void> updateStatus(
      String id,
      String status,
      ) async {
    await _firestore
        .collection(_collection)
        .doc(id)
        .update({
      'status': status,
    });
  }
}