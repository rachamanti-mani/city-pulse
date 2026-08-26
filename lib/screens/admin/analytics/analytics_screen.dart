import 'package:flutter/material.dart';

import '../../../services/analytics_service.dart';
import 'widgets/dashboard_stat_card.dart';
import 'widgets/analytics_section.dart';
import 'widgets/recent_activity_card.dart';
import '../news/news_details_screen.dart';
import '../events/event_details_screen.dart';
import '../complaints/complaint_details_screen.dart';
import '../../../features/news/models/news_model.dart';
import '../users/user_details_screen.dart';
import 'widgets/charts/complaint_pie_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();

  bool isLoading = true;

  int totalUsers = 0;
  int approvedNews = 0;
  int pendingNews = 0;
  int approvedEvents = 0;
  int pendingEvents = 0;
  int totalComplaints = 0;
  int pendingComplaints = 0;
  int inProgressComplaints = 0;
  int resolvedComplaints = 0;
  Map<String, dynamic>? latestNews;
  Map<String, dynamic>? latestEvent;
  Map<String, dynamic>? latestComplaint;
  Map<String, dynamic>? latestUser;
  Map<String, int> complaintCategoryStats = {};
  bool hasAccess = false;
  bool checkingAccess = true;

  Future<void> checkAccess() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    final role = doc.data()?["role"] ?? "admin";

    if (!mounted) return;

    if (role != "super_admin") {
      setState(() {
        checkingAccess = false;
        hasAccess = false;
      });
      return;
    }

    setState(() {
      hasAccess = true;
      checkingAccess = false;
    });

    await loadAnalytics();
  }

  @override
  void initState() {
    super.initState();
    checkAccess();
  }

  Future<void> loadAnalytics() async {
    totalUsers =
    await _analyticsService.getTotalUsers();

    approvedNews =
    await _analyticsService.getApprovedNews();

    pendingNews =
    await _analyticsService.getPendingNews();

    approvedEvents =
    await _analyticsService.getApprovedEvents();

    pendingEvents =
    await _analyticsService.getPendingEvents();

    totalComplaints =
    await _analyticsService.getTotalComplaints();

    pendingComplaints =
    await _analyticsService.getPendingComplaints();

    inProgressComplaints =
    await _analyticsService.getInProgressComplaints();

    resolvedComplaints =
    await _analyticsService.getResolvedComplaints();

    latestNews =
    await _analyticsService.getLatestNews();

    latestEvent =
    await _analyticsService.getLatestEvent();

    latestComplaint =
    await _analyticsService.getLatestComplaint();

    latestUser =
    await _analyticsService.getLatestUser();

    complaintCategoryStats =
    await _analyticsService.getComplaintCategoryStats();

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (checkingAccess) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!hasAccess) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Access Denied"),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(
                Icons.lock,
                color: Colors.red,
                size: 90,
              ),

              SizedBox(height: 20),

              Text(
                "Access Denied",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 10),

              Text(
                "Only Super Admin can access Analytics.",
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics Dashboard"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [

                  Text(
                    "👋 Welcome Admin",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "Here's what's happening in City Pulse today.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),

                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Overview",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.82,
            children: [

              DashboardStatCard(
                icon: Icons.people,
                title: "Users",
                count: totalUsers,
                color: Colors.blue,
              ),

              DashboardStatCard(
                icon: Icons.article,
                title: "News",
                count: approvedNews + pendingNews,
                color: Colors.green,
              ),

              DashboardStatCard(
                icon: Icons.event,
                title: "Events",
                count: approvedEvents + pendingEvents,
                color: Colors.orange,
              ),

              DashboardStatCard(
                icon: Icons.report_problem,
                title: "Complaints",
                count: totalComplaints,
                color: Colors.red,
              ),

            ],
          ),
          const SizedBox(height: 24),

          AnalyticsSection(
            title: "📰 News Statistics",
            items: [
              AnalyticsItem(
                label: "Approved",
                value: approvedNews,
                icon: Icons.check_circle,
                color: Colors.green,
              ),
              AnalyticsItem(
                label: "Pending",
                value: pendingNews,
                icon: Icons.hourglass_top,
                color: Colors.orange,
              ),
            ],
          ),

          const SizedBox(height: 16),

          AnalyticsSection(
            title: "📅 Event Statistics",
            items: [
              AnalyticsItem(
                label: "Approved",
                value: approvedEvents,
                icon: Icons.check_circle,
                color: Colors.green,
              ),
              AnalyticsItem(
                label: "Pending",
                value: pendingEvents,
                icon: Icons.hourglass_top,
                color: Colors.orange,
              ),
            ],
          ),

          const SizedBox(height: 16),

          AnalyticsSection(
            title: "🚨 Complaint Statistics",
            items: [
              AnalyticsItem(
                label: "Pending",
                value: pendingComplaints,
                icon: Icons.hourglass_empty,
                color: Colors.orange,
              ),
              AnalyticsItem(
                label: "In Progress",
                value: inProgressComplaints,
                icon: Icons.build,
                color: Colors.blue,
              ),
              AnalyticsItem(
                label: "Resolved",
                value: resolvedComplaints,
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (complaintCategoryStats.isNotEmpty)
            ComplaintPieChart(
              data: complaintCategoryStats,
            ),

          const SizedBox(height: 24),
        const SizedBox(height: 25),

        const Text(
          "🕒 Recent Activity",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

          if (latestNews != null)
            RecentActivityCard(
              icon: Icons.article,
              color: Colors.green,
              title: "Latest News",
              subtitle: latestNews!["title"] ?? "",
              status: latestNews!["status"] ?? "",
              extraInfo:
              latestNews!["city"] ??
                  latestNews!["location"] ??
                  "",
              time: latestNews!["createdAt"] != null
                  ? latestNews!["createdAt"]
                  .toDate()
                  .toString()
                  .split(" ")
                  .first
                  : "",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NewsDetailsScreen(
                      news: NewsModel.fromMap(latestNews!),
                      showActions: false,
                    ),
                  ),
                );
              },
            ),

          if (latestEvent != null)
            RecentActivityCard(
              icon: Icons.event,
              color: Colors.orange,
              title: "Latest Event",
              subtitle: latestEvent!["title"] ?? "",
              status: latestEvent!["status"] ?? "",
              extraInfo: latestEvent!["location"] ?? "",
              time: latestEvent!["timestamp"] != null
                  ? latestEvent!["timestamp"]
                  .toDate()
                  .toString()
                  .split(" ")
                  .first
                  : "",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailsScreen(
                      docId: latestEvent!["docId"],
                      eventData: latestEvent!,
                      showActions: false,
                    ),
                  ),
                );
              },
            ),

          if (latestComplaint != null)
            RecentActivityCard(
              icon: Icons.report_problem,
              color: Colors.red,
              title: "Latest Complaint",
              subtitle: latestComplaint!["title"] ?? "",
              status: latestComplaint!["status"] ?? "",
              extraInfo:
              latestComplaint!["location"] ??
                  latestComplaint!["category"] ??
                  "",
              time: latestComplaint!["timestamp"] != null
                  ? latestComplaint!["timestamp"]
                  .toDate()
                  .toString()
                  .split(" ")
                  .first
                  : latestComplaint!["date"] != null
                  ? latestComplaint!["date"]
                  .toString()
                  .split("T")
                  .first
                  : "",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ComplaintDetailsScreen(
                      docId: latestComplaint!["docId"],
                      complaintData: latestComplaint!,
                      showActions: false,
                    ),
                  ),
                );
              },
            ),

          if (latestUser != null)
            RecentActivityCard(
              icon: Icons.person,
              color: Colors.blue,
              title: "Newest User",
              subtitle:
              latestUser!["name"] ??
                  latestUser!["email"] ??
                  "User",
              extraInfo:
              latestUser!["name"] != null
                  ? latestUser!["email"] ?? ""
                  : "",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserDetailsScreen(
                      userId: latestUser!["uid"] ??
                          latestUser!["id"] ??
                          latestUser!["docId"] ??
                          "",
                      userData: latestUser!,
                    ),
                  ),
                );
              },
            ),

    const SizedBox(height: 20),
  ]
      ),
    );
  }
}