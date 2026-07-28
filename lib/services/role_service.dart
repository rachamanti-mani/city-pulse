import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RoleService {
  static Future<String> getCurrentUserRole() async {
    final user = FirebaseAuth.instance.currentUser;

    debugPrint("========== ROLE DEBUG ==========");
    debugPrint("UID: ${user?.uid}");
    debugPrint("Email: ${user?.email}");

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();

    debugPrint("Document Exists: ${doc.exists}");
    debugPrint("Document Data: ${doc.data()}");

    final role =
    (doc.data()?['role'] ?? "citizen").toString().trim();

    debugPrint("Final Role: [$role]");
    debugPrint("===============================");

    return role;
  }
}