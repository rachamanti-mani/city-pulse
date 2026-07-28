import 'package:flutter/foundation.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/favorite_model.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _favorites =>
      _firestore.collection('favorites');

  /// Save a favorite
  Future<void> saveFavorite({
    required String type,
    required String referenceId,
    required String title,
    required String subtitle,
    required String imageUrl,
  }) async {
    try {
      final uid = _auth.currentUser!.uid;

      debugPrint("Current UID: $uid");
      debugPrint("Saving favorite: $referenceId");

      final favorite = FavoriteModel(
        id: '',
        userId: uid,
        type: type,
        referenceId: referenceId,
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        savedAt: DateTime.now(),
      );

      final docRef = _favorites.doc("${uid}_$referenceId");

      try {
        final docRef = _favorites.doc("${uid}_$referenceId");

        await docRef.set(favorite.toMap());

        final snapshot = await docRef.get();

        print("Document exists: ${snapshot.exists}");
        print(snapshot.data());

      } catch (e) {
        print("SAVE ERROR: $e");
      }
      final doc = await docRef.get();

      print("Document exists: ${doc.exists}");
      print(doc.data());
    } catch (e) {
      debugPrint("SAVE ERROR: $e");
      rethrow;
    }
  }

  /// Remove favorite
  Future<void> removeFavorite(String referenceId) async {
    final uid = _auth.currentUser!.uid;

    await _favorites
        .doc("${uid}_$referenceId")
        .delete();
  }

  /// Check whether an item is already saved
  Future<bool> isFavorite(String referenceId) async {
    final uid = _auth.currentUser!.uid;

    final doc = await _favorites
        .doc("${uid}_$referenceId")
        .get();

    return doc.exists;
  }

  /// Get all favorites of a type
  Stream<List<FavoriteModel>> getFavorites(String type) {
    final uid = _auth.currentUser!.uid;

    return _favorites
        .where('userId', isEqualTo: uid)
        .where('type', isEqualTo: type)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) => FavoriteModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}