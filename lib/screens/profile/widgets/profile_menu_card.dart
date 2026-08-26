import 'package:flutter/material.dart';

import '../../admin/admin_dashboard_screen.dart';
import '../pages/emergency_contacts_page.dart';
import '../pages/my_contributions_screen.dart';

class ProfileMenuCard extends StatelessWidget {
  final bool isAdmin;

  const ProfileMenuCard({
    super.key,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _buildItem(
            Icons.campaign,
            "My Contributions",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyContributionsScreen(),
                ),
              );
            },
          ),

          const Divider(height: 1),

          _buildItem(
            Icons.emergency,
            "Emergency Contacts",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EmergencyContactsPage(),
                ),
              );
            },
          ),

          // Show only for Admins
          if (isAdmin) ...[
            const Divider(height: 1),

            _buildItem(
              Icons.admin_panel_settings,
              "Admin Panel",
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminDashboardScreen(),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItem(
      IconData icon,
      String title,
      VoidCallback onTap,
      ) {
    return ListTile(
      leading: Icon(
        icon,
        color: Colors.blue,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
      ),
      onTap: onTap,
    );
  }
}