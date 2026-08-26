import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String category;
  final String type;
  final String actionType;
  final String actionId;
  final bool isRead;
  final DateTime createdAt;
  final String createdBy;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.category,
    required this.type,
    required this.actionType,
    required this.actionId,
    required this.isRead,
    required this.createdAt,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'category': category,
      'type': type,
      'actionType': actionType,
      'actionId': actionId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      category: map['category'] ?? '',
      type: map['type'] ?? '',
      actionType: map['actionType'] ?? '',
      actionId: map['actionId'] ?? '',
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      createdBy: map['createdBy'] ?? '',
    );
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    String? category,
    String? type,
    String? actionType,
    String? actionId,
    bool? isRead,
    DateTime? createdAt,
    String? createdBy,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      category: category ?? this.category,
      type: type ?? this.type,
      actionType: actionType ?? this.actionType,
      actionId: actionId ?? this.actionId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}