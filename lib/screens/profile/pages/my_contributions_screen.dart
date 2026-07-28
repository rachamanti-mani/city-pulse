import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/contribution.dart';
import '../../../services/contribution_service.dart';

class MyContributionsScreen extends StatefulWidget {
  const MyContributionsScreen({super.key});

  @override
  State<MyContributionsScreen> createState() =>
      _MyContributionsScreenState();
}

class _MyContributionsScreenState
    extends State<MyContributionsScreen> {

  final ContributionService _service =
  ContributionService();

  List<Contribution> contributions = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadContributions();
  }

  Future<void> loadContributions() async {
    final data = await _service.getMyContributions();

    setState(() {
      contributions = data;
      isLoading = false;
    });
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return Colors.green;

      case "pending":
        return Colors.orange;

      case "rejected":
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  IconData typeIcon(String type) {
    return type == "News"
        ? Icons.article
        : Icons.event;
  }

  Color typeColor(String type) {
    return type == "News"
        ? Colors.blue
        : Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Contributions"),
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )

          : contributions.isEmpty

          ? const Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [

            Icon(
              Icons.inbox,
              size: 90,
              color: Colors.grey,
            ),

            SizedBox(height: 20),

            Text(
              "No Contributions Yet",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 10),

            Text(
              "Start posting News or Events.",
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )

          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: contributions.length,
        itemBuilder: (context, index) {
          final item = contributions[index];

          return ContributionCard(
            icon: typeIcon(item.type),
            color: typeColor(item.type),
            title: item.title,
            category: item.type,
            status: item.status,
            statusColor:
            statusColor(item.status),
            date: DateFormat(
              "dd MMM yyyy",
            ).format(item.date),
          );
        },
      ),
    );
  }
}

class ContributionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String category;
  final String status;
  final Color statusColor;
  final String date;

  const ContributionCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.category,
    required this.status,
    required this.statusColor,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(
                icon,
                color: color,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    category,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const Spacer(),

                      Text(
                        date,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}