import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/notification_model.dart';
import '../../services/notification_service.dart';
import '../../services/notification_navigation_service.dart';
import 'widgets/notification_card.dart';
import 'widgets/notification_empty.dart';
import 'widgets/notification_section.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Please sign in to view notifications.',
          ),
        ),
      );
    }

    final uid = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: () async {
              await NotificationService.instance
                  .markAllAsRead(uid);

              if (!context.mounted) return;

              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    'All notifications marked as read.',
                  ),
                ),
              );
            },
            icon: const Icon(
              Icons.done_all_rounded,
            ),
            label: const Text('Read All'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<
          List<NotificationModel>>(
        stream: NotificationService.instance
            .getNotificationHistory(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load notifications.\n\n'
                      '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final notifications =
              snapshot.data ?? [];

          // Welcome is intentionally excluded because
          // it should not appear as a normal notification.
          final visibleNotifications =
          notifications
              .where(
                (notification) =>
            notification.title !=
                'Welcome',
          )
              .toList();

          if (visibleNotifications.isEmpty) {
            return const NotificationEmpty();
          }

          return ListView.builder(
            padding: const EdgeInsets.only(
              bottom: 24,
            ),
            itemCount:
            visibleNotifications.length + 1,
            itemBuilder: (
                context,
                index,
                ) {
              if (index == 0) {
                return const NotificationSection(
                  title: 'Notifications',
                );
              }

              final notification =
              visibleNotifications[index - 1];

              return NotificationCard(
                notification: notification,
                onTap: () async {
                  if (!notification.isRead) {
                    await NotificationService
                        .instance
                        .markAsRead(
                      userId: uid,
                      notificationId:
                      notification.id,
                    );
                  }

                  if (!context.mounted) {
                    return;
                  }

                  await NotificationNavigationService
                      .instance
                      .open(
                    context,
                    notification,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}