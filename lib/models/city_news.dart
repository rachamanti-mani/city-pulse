import 'package:cloud_firestore/cloud_firestore.dart';

class CityNews {
  final String id;
  final String title;
  final String description;
  final String location;
  final Timestamp? timestamp;

  CityNews({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    this.timestamp,
  });

  factory CityNews.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return CityNews(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      timestamp: data['timestamp'] as Timestamp?,
    );
  }
}