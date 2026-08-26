import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cp_empty_state.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../widgets/notification_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await NotificationService.instance.markAllAsRead();
            },
            child: const Text("Read All"),
          ),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: NotificationService.instance.notificationStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final notifications = snapshot.data!
              .where((n) => n.title != "Welcome")
              .toList();
          if (notifications.isEmpty) {
            return const CpEmptyState(
              icon: Icons.notifications_none,
              title: "No Notifications",
              subtitle:
              "You'll receive updates about News, Events, Complaints and your account here.",
            );
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];

              return NotificationCard(
                notification: notification,
              );
            },
          );
        },
      ),
    );
  }
}