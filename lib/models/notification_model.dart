import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final String category;
  final String priority;
  final bool isRead;
  final String route;
  final String referenceId;
  final Timestamp createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.category,
    required this.priority,
    required this.isRead,
    required this.route,
    required this.referenceId,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(
      String id,
      Map<String, dynamic> data,
      ) {
    return NotificationModel(
      id: id,
      title: data["title"] ?? "",
      message: data["message"] ?? "",
      type: data["type"] ?? "",
      category: data["category"] ?? "",
      priority: data["priority"] ?? "medium",
      isRead: data["isRead"] ?? false,
      route: data["route"] ?? "",
      referenceId: data["referenceId"] ?? "",
      createdAt: data["createdAt"] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "message": message,
      "type": type,
      "category": category,
      "priority": priority,
      "isRead": isRead,
      "route": route,
      "referenceId": referenceId,
      "createdAt": createdAt,
    };
  }
}