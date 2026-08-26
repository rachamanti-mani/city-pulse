import 'package:flutter/material.dart';

import '../../../models/contribution.dart';
import '../../../services/contribution_service.dart';

class CitizenImpactCard extends StatefulWidget {
  final int refreshKey;

  const CitizenImpactCard({
    super.key,
    required this.refreshKey,
  });

  @override
  State<CitizenImpactCard> createState() =>
      _CitizenImpactCardState();
}

  @override
  State<CitizenImpactCard> createState() =>
      _CitizenImpactCardState();

class _CitizenImpactCardState
    extends State<CitizenImpactCard> {

  final ContributionService _service =
  ContributionService();

  int total = 0;
  int approved = 0;
  int pending = 0;
  int rejected = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadImpact();
  }
  @override
  void didUpdateWidget(
      covariant CitizenImpactCard oldWidget,
      ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshKey != widget.refreshKey) {
      loadImpact();
    }
  }
  Future<void> loadImpact() async {
    final List<Contribution> list =
    await _service.getMyContributions();

    total = list.length;

    approved = list
        .where((e) => e.status.toLowerCase() == "approved")
        .length;

    pending = list
        .where((e) => e.status.toLowerCase() == "pending")
        .length;

    rejected = list
        .where((e) => e.status.toLowerCase() == "rejected")
        .length;

    setState(() {
      isLoading = false;
    });
  }

  Widget buildTile(
      String title,
      int value,
      Color color,
      ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : Column(
          children: [

            const Row(
              children: [

                Icon(
                  Icons.analytics,
                  color: Colors.blue,
                ),

                SizedBox(width: 8),

                Text(
                  "Citizen Impact",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            Row(
              children: [

                buildTile(
                  "Posts",
                  total,
                  Colors.blue,
                ),

                buildTile(
                  "Approved",
                  approved,
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                buildTile(
                  "Pending",
                  pending,
                  Colors.orange,
                ),

                buildTile(
                  "Rejected",
                  rejected,
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}