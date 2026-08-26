import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class UserService {
  UserService._();

  static final UserService instance = UserService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ================= GET CURRENT USER =================

  Future<UserModel> getCurrentUser() async {
    final uid = _auth.currentUser!.uid;

    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    final data = doc.data()!;

    return UserModel(
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      city: data['city'] ?? '',
      reputation: data['reputation'] ?? 0,
      role: (data['role'] ?? 'citizen').toString().trim(),
    );
  }

  // ================= UPDATE USER =================

  Future<void> updateUser({
    required String fullName,
    required String phone,
    required String city,
  }) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('users').doc(uid).update({
      'fullName': fullName,
      'phone': phone,
      'city': city,
    });
  }

  // ================= UPDATE FCM TOKEN =================

  Future<void> updateFCMToken(String token) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('users').doc(uid).update({
      'fcmToken': token,
    });
  }

  // ================= REAL-TIME USER STREAM =================

  Stream<UserModel> getCurrentUserStream() {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      final data = doc.data()!;

      return UserModel(
        fullName: data['fullName'] ?? '',
        email: data['email'] ?? '',
        phone: data['phone'] ?? '',
        city: data['city'] ?? '',
        reputation: data['reputation'] ?? 0,
        role: (data['role'] ?? 'citizen').toString().trim(),
      );
    });
  }
}