import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../models/sos_model.dart';

class SOSService {
  SOSService._();

  static final SOSService instance = SOSService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> sendSOS() async {
    // Current User
    final user = _auth.currentUser!;

    final userDoc = await _firestore
        .collection("users")
        .doc(user.uid)
        .get();

    final data = userDoc.data()!;

    // Current Location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );

    // Convert to Address
    List<Placemark> placemarks =
    await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    final place = placemarks.first;

    final address =
        "${place.street}, ${place.locality}, ${place.administrativeArea}";

    // Google Maps Link
    final mapsUrl =
        "https://maps.google.com/?q=${position.latitude},${position.longitude}";

    final id = const Uuid().v4();

    final sos = SOSModel(
      id: id,
      userId: user.uid,
      userName: data["fullName"] ?? "",
      phone: data["phone"] ?? "",
      city: data["city"] ?? "",
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
      mapsUrl: mapsUrl,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection("emergency_sos")
        .doc(id)
        .set(sos.toMap());
  }
}