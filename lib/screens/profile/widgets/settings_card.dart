import 'package:flutter/material.dart';


class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key});

  @override
  Widget build(BuildContext context) {

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          // Notifications
          ListTile(
            leading: const Icon(
              Icons.notifications,
              color: Colors.blue,
            ),
            title: const Text(
              "Notifications",
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text(
              "View your activity notifications",
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: () {
              // TODO: Open Notification Screen
            },
          ),
        ],
      ),
    );
  }
}