import 'package:flutter/material.dart';

import '../../../models/notification_model.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
  });
  String _getTime(dynamic timestamp) {
    if (timestamp == null) return "Just now";

    final date = timestamp.toDate();
    final now = DateTime.now();

    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return "Just now";
    }

    if (difference.inMinutes < 60) {
      return "${difference.inMinutes} min ago";
    }

    if (difference.inHours < 24) {
      return "${difference.inHours} hr ago";
    }

    if (difference.inDays == 1) {
      return "Yesterday";
    }

    return "${difference.inDays} days ago";
  }

  Color getColor() {
    switch (notification.type) {
      case "complaint":
        return Colors.orange;

      case "news":
        return Colors.blue;

      case "event":
        return Colors.purple;

      case "account":
        return Colors.indigo;

      case "app":
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  IconData getIcon() {
    switch (notification.type) {
      case "complaint":
        return Icons.report_problem_rounded;

      case "news":
        return Icons.newspaper_rounded;

      case "event":
        return Icons.event_rounded;

      case "account":
        return Icons.person_rounded;

      case "app":
        return Icons.phone_android_rounded;

      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getColor();

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            children: [

              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                  ),
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [

                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                            color.withValues(alpha: 0.12),
                            child: Icon(
                              getIcon(),
                              color: color,
                              size: 20,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: notification.isRead
                                    ? FontWeight.w500
                                    : FontWeight.bold,
                              ),
                            ),
                          ),

                          if (!notification.isRead)
                            const Icon(
                              Icons.circle,
                              color: Colors.blue,
                              size: 11,
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        notification.message,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [

                          const Icon(
                            Icons.schedule_rounded,
                            size: 15,
                            color: Colors.grey,
                          ),

                          const SizedBox(width: 5),

                          Text(
                            _getTime(notification.createdAt),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}