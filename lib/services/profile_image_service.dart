import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> uploadProfileImage(File image) async {
    final uid = _auth.currentUser!.uid;

    final ref = _storage
        .ref()
        .child("profile_images")
        .child("$uid.jpg");

    await ref.putFile(image);

    final imageUrl = await ref.getDownloadURL();

    await _firestore.collection("users").doc(uid).update({
      "profileImage": imageUrl,
    });

    return imageUrl;
  }
}