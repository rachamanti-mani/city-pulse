import 'package:flutter/material.dart';

import 'change_role_dialog.dart';
import 'user_details_screen.dart';

class UserCard extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> userData;
  final bool canChangeRole;

  const UserCard({
    super.key,
    required this.userId,
    required this.userData,
    required this.canChangeRole,
  });

  String getRoleText(String role) {
    switch (role) {
      case "super_admin":
        return "👑 Super Administrator";
      case "admin":
        return "🛡️ Administrator";
      default:
        return "👤 Citizen";
    }
  }

  Color getRoleColor(String role) {
    switch (role) {
      case "super_admin":
        return Colors.deepPurple;
      case "admin":
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = (userData["role"] ?? "citizen").toString().trim();

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Row(
              children: [

                CircleAvatar(
                  radius: 28,
                  child: Text(
                    (userData["fullName"] ?? "U")
                        .toString()
                        .substring(0, 1)
                        .toUpperCase(),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        userData["fullName"] ?? "Unknown",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        userData["email"] ?? "",
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: getRoleColor(role).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          getRoleText(role),
                          style: TextStyle(
                            color: getRoleColor(role),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [

                const Icon(Icons.location_on, size: 18),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    userData["city"] ?? "Unknown City",
                  ),
                ),

                const Icon(Icons.workspace_premium, size: 18),

                const SizedBox(width: 6),

                Text(
                  "${userData["reputation"] ?? 0}",
                ),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              children: [

                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.visibility),
                    label: const Text("Details"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDetailsScreen(
                            userId: userId,
                            userData: userData,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 10),

                if (canChangeRole)
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text("Role"),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => ChangeRoleDialog(
                            userId: userId,
                            currentRole: role,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}