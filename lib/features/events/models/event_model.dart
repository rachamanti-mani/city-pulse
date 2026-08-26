import 'package:cloud_firestore/cloud_firestore.dart';

import 'event_status.dart';

class EventModel {
final String id;

final String title;
final String description;
final List<String> imageUrls;

final String location;
final String city;
final String category;

final DateTime eventDateTime;

final String organizerId;
final String organizerName;

final EventStatus status;
final String? rejectionReason;

final int likes;
final int views;

final DateTime createdAt;
final DateTime? approvedAt;
final String? approvedBy;

const EventModel({
required this.id,
required this.title,
required this.description,
required this.imageUrls,
required this.location,
required this.city,
required this.category,
required this.eventDateTime,
required this.organizerId,
required this.organizerName,
required this.status,
this.rejectionReason,
required this.likes,
required this.views,
required this.createdAt,
this.approvedAt,
this.approvedBy,
});

Map<String, dynamic> toMap() {
return {
'id': id,
'title': title,
'description': description,
'imageUrls': imageUrls,
'location': location,
'city': city,
'category': category,
'eventDateTime': Timestamp.fromDate(eventDateTime),
'organizerId': organizerId,
'organizerName': organizerName,
'status': status.value,
'rejectionReason': rejectionReason,
'likes': likes,
'views': views,
'createdAt': Timestamp.fromDate(createdAt),
'approvedAt':
approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
'approvedBy': approvedBy,
};
}

factory EventModel.fromMap(Map<String, dynamic> map) {
return EventModel(
id: map['id'] ?? '',
title: map['title'] ?? '',
description: map['description'] ?? '',
imageUrls: List<String>.from(map['imageUrls'] ?? []),
location: map['location'] ?? '',
city: map['city'] ?? '',
category: map['category'] ?? '',
eventDateTime:
(map['eventDateTime'] as Timestamp).toDate(),
organizerId: map['organizerId'] ?? '',
organizerName: map['organizerName'] ?? '',
status: EventStatusExtension.fromString(
map['status'] ?? 'Pending',
),
rejectionReason: map['rejectionReason'],
likes: map['likes'] ?? 0,
views: map['views'] ?? 0,
createdAt: (map['createdAt'] as Timestamp).toDate(),
