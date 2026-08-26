import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'analytics/analytics_screen.dart';
import 'complaints/complaint_management_screen.dart';
import 'events/pending_events_screen.dart';
import 'news/pending_news_screen.dart';
import 'settings/admin_settings_screen.dart';
import 'users/manage_users_screen.dart';
import 'reports/content_reports_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  static const Color primary = Color(0xff1565C0);
  static const Color background = Color(0xffF5F7FB);

  String role = "admin";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRole();
  }

  Future<void> loadRole() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (!mounted) return;

      setState(() {
        role = doc.data()?["role"] ?? "admin";
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        backgroundColor: primary,
        title: Text(
          role == "super_admin"
              ? "Super Admin Dashboard"
              : "Admin Dashboard",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [

          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  role == "super_admin"
                      ? "Welcome Super Admin 👋"
                      : "Welcome Admin 👋",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Manage users, approve news & events, monitor complaints and analytics.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(18),
              crossAxisCount: 2,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              childAspectRatio: .95,
              children: [

                // SUPER ADMIN ONLY
                if (role == "super_admin")
                  _dashboardCard(
                    context,
                    icon: Icons.people,
                    title: "Manage Users",
                    subtitle: "Users",
                    color: Colors.blue,
                    screen: const ManageUsersScreen(),
                  ),

                _dashboardCard(
                  context,
                  icon: Icons.article,
                  title: "Pending News",
                  subtitle: "Approve News",
                  color: Colors.green,
                  screen: const PendingNewsScreen(),
                ),

                _dashboardCard(
                  context,
                  icon: Icons.event,
                  title: "Pending Events",
                  subtitle: "Approve Events",
                  color: Colors.orange,
                  screen: const PendingEventsScreen(),
                ),

                _dashboardCard(
                  context,
                  icon: Icons.report_problem,
                  title: "Complaints",
                  subtitle: "User Reports",
                  color: Colors.red,
                  screen: ComplaintManagementScreen(),
                ),
                _dashboardCard(
                  context,
                  icon: Icons.flag_rounded,
                  title: "Content Reports",
                  subtitle: "Reported Content",
                  color: Colors.deepOrange,
                  screen: const ContentReportsScreen(),
                ),

                // SUPER ADMIN ONLY
                if (role == "super_admin")
                  _dashboardCard(
                    context,
                    icon: Icons.analytics,
                    title: "Analytics",
                    subtitle: "Dashboard",
                    color: Colors.purple,
                    screen: const AnalyticsScreen(),
                  ),

                _dashboardCard(
                  context,
                  icon: Icons.settings,
                  title: "Settings",
                  subtitle: "Configuration",
                  color: Colors.grey,
                  screen: const AdminSettingsScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashboardCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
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
                backgroundColor: color.withValues(alpha: 0.15),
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

              const SizedBox(height: 6),

              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}