import 'package:cloud_firestore/cloud_firestore.dart';

class CityEvent {
  final String id;
  final String title;
  final String description;
  final String location;
  final String date;
  final String time;
  final List<String> imageUrls;
  final String? externalLink;
  final Timestamp? timestamp;

  CityEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
    required this.time,
    required this.imageUrls,
    this.externalLink,
    this.timestamp,
  });

  factory CityEvent.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return CityEvent(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      imageUrls: List<String>.from(
        data['imageUrls'] ?? [],
      ),
      externalLink: data['externalLink']?.toString(),
      timestamp: data['timestamp'] as Timestamp?,
    );
  }
}