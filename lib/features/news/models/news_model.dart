import 'package:cloud_firestore/cloud_firestore.dart';

import 'news_status.dart';

class NewsModel {
  final String id;
  final String title;
  final String description;
  final List<String> imageUrls;
  final String location;
  final String city;
  final String category;

  final String reporterId;
  final String reporterName;

  final NewsStatus status;
  final String? rejectionReason;

  final int likes;
  final int views;

  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? approvedBy;

  const NewsModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrls,
    required this.location,
    required this.city,
    required this.category,
    required this.reporterId,
    required this.reporterName,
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
      'reporterId': reporterId,
      'reporterName': reporterName,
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

  factory NewsModel.fromMap(Map<String, dynamic> map) {
    return NewsModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrls: List<String>.from(
        map['imageUrls'] ?? [],
      ),
      location: map['location'] ?? '',
      city: map['city'] ?? '',
      category: map['category'] ?? '',
      reporterId: map['reporterId'] ?? '',
      reporterName: map['reporterName'] ?? '',
      status: NewsStatusExtension.fromString(
        map['status'] ?? 'Pending',
      ),
      rejectionReason: map['rejectionReason'],
      likes: map['likes'] ?? 0,
      views: map['views'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      approvedAt: map['approvedAt'] != null
          ? (map['approvedAt'] as Timestamp).toDate()
          : null,
      approvedBy: map['approvedBy'],
    );
  }

  NewsModel copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? imageUrls,
    String? location,
    String? city,
    String? category,
    String? reporterId,
    String? reporterName,
    NewsStatus? status,
    String? rejectionReason,
    int? likes,
    int? views,
    DateTime? createdAt,
    DateTime? approvedAt,
    String? approvedBy,
  }) {
    return NewsModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrls: imageUrls ?? this.imageUrls,
      location: location ?? this.location,
      city: city ?? this.city,
      category: category ?? this.category,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      likes: likes ?? this.likes,
      views: views ?? this.views,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      approvedBy: approvedBy ?? this.approvedBy,
    );
  }
}