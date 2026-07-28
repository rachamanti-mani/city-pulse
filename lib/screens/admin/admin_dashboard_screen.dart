import 'package:flutter/material.dart';

import 'analytics/analytics_screen.dart';
import 'complaints/complaint_management_screen.dart';
import 'events/pending_events_screen.dart';
import 'news/pending_news_screen.dart';
import 'settings/admin_settings_screen.dart';
import 'users/manage_users_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Super Admin Dashboard"),
        centerTitle: true,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [

          _dashboardCard(
            context,
            icon: Icons.people,
            title: "Manage Users",
            color: Colors.blue,
            screen: const ManageUsersScreen(),
          ),

          _dashboardCard(
            context,
            icon: Icons.article,
            title: "Pending News",
            color: Colors.green,
            screen: const PendingNewsScreen(),
          ),

          _dashboardCard(
            context,
            icon: Icons.event,
            title: "Pending Events",
            color: Colors.orange,
            screen: const PendingEventsScreen(),
          ),

          _dashboardCard(
            context,
            icon: Icons.report_problem,
            title: "Complaints",
            color: Colors.red,
            screen:  ComplaintManagementScreen(),
          ),

          _dashboardCard(
            context,
            icon: Icons.analytics,
            title: "Analytics",
            color: Colors.purple,
            screen: AnalyticsScreen(),
          ),

          _dashboardCard(
            context,
            icon: Icons.settings,
            title: "Settings",
            color: Colors.grey,
            screen: AdminSettingsScreen(),
          ),
        ],
      ),
    );
  }

  Widget _dashboardCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Color color,
        required Widget screen,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => screen,
          ),
        );
      },
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}