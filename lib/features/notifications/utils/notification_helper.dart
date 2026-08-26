import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/notification_model.dart';
import '../models/notification_category.dart';
import '../models/notification_type.dart';

class NotificationHelper {
  NotificationHelper._();

  static IconData getIcon(NotificationModel notification) {
    switch (notification.category) {
      case NotificationCategory.news:
        return Icons.article_rounded;

      case NotificationCategory.event:
        return Icons.event;

      case NotificationCategory.complaint:
        return Icons.report_problem_rounded;

      case NotificationCategory.account:
        return Icons.person;

      case NotificationCategory.trusted:
        return Icons.verified;

      case NotificationCategory.app:
        return Icons.notifications_active;

      default:
        return Icons.notifications;
    }
  }

  static Color getColor(NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.approved:
      case NotificationType.resolved:
      case NotificationType.completed:
        return AppColors.success;

      case NotificationType.rejected:
      case NotificationType.warning:
        return AppColors.error;

      case NotificationType.update:
        return AppColors.info;

      default:
        return AppColors.primary;
    }
  }

  static String formatTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}