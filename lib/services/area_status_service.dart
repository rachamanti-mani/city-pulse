import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/area_status.dart';

class AreaStatusService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AreaStatus> getAreaStatus(String area) async {
    final doc =
    await _firestore.collection('area_status').doc(area).get();

    if (!doc.exists) {
      throw Exception("Area status not found");
    }

    return AreaStatus.fromMap(doc.data()!);
  }
}