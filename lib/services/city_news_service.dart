import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/city_news.dart';

class CityNewsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<CityNews>> getLatestNews() async {
    final snapshot = await _firestore
        .collection('city_news')
        .where('status', isEqualTo: 'approved')
        .orderBy('timestamp', descending: true)
        .limit(2)
        .get();

    print("Latest News Count: ${snapshot.docs.length}");

    return snapshot.docs
        .map((doc) => CityNews.fromFirestore(doc))
        .toList();
  }

  Future<List<CityNews>> getAllNews() async {
    final snapshot = await _firestore
        .collection('city_news')
        .where('status', isEqualTo: 'approved')
        .orderBy('timestamp', descending: true)
        .limit(2)
        .get();

    print("Documents found: ${snapshot.docs.length}");

    return snapshot.docs
        .map((doc) => CityNews.fromFirestore(doc))
        .toList();
  }
}