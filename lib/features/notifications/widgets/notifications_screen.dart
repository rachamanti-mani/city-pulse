import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cp_section_title.dart';
import '../widgets/notification_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: () {
              // TODO: Mark all as read
            },
            child: const Text('Read All'),
          ),
        ],
      ),
        return Dismissible(
        key: ValueKey(notification.id),
    direction: DismissDirection.endToStart,

    background: Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    color: Colors.red,
    child: const Icon(
    Icons.delete,
    color: Colors.white,
    ),
    ),

    confirmDismiss: (direction) async {
    return await showDialog<bool>(
    context: context,
    builder: (context) {
    return AlertDialog(
    title: const Text('Delete Notification'),
    content: const Text(
    'Are you sure you want to delete this notification?',
    ),
    actions: [
    TextButton(
    onPressed: () => Navigator.pop(context, false),
    child: const Text('Cancel'),
    ),
    FilledButton(
    onPressed: () => Navigator.pop(context, true),
    child: const Text('Delete'),
    ),
    ],
    );
    },
    ) ??
    false;
    },

    onDismissed: (_) async {
    await NotificationService.instance
        .deleteNotification(notification.id);

    if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
    content: Text('Notification deleted'),
    ),
    );
    }
    },

    child: NotificationCard(
    notification: notification,
    ),
    );
    );
  }
}