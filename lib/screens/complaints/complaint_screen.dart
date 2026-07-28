import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/complaint_service.dart';
import 'complaint_form_screen.dart';
import 'complaint_category_screen.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  bool historyExpanded = false;

  void _openForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ComplaintCategoryScreen(),      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complaintService = context.watch<ComplaintService>();

    final complaints = complaintService.complaints;

    final count = complaintService.count;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Citizen Complaints"),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text("Report"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE65100), Color(0xFFFF9800)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.campaign, color: Colors.white, size: 36),
                  const SizedBox(height: 12),
                  const Text(
                    "Report civic issues",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    count == 0
                        ? "No reports filed yet. Tap Report to submit road, water, garbage, or power issues."
                        : "You have $count report${count == 1 ? '' : 's'} on record.",
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _ActionCard(
              icon: Icons.add_circle_outline,
              iconColor: Colors.orange,
              title: "Report New Complaint",
              subtitle: "Photo, location, and category",
              onTap: () => _openForm(context),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.history,
              iconColor: Colors.blue,
              title: "Complaint History",
              subtitle: count == 0
                  ? "View past submissions"
                  : "$count submission${count == 1 ? '' : 's'} saved on this device",
              onTap: () {
                setState(() {
                  historyExpanded = !historyExpanded;
                });
              },
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),

              crossFadeState: historyExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,

              firstChild: const SizedBox(),

              secondChild: complaints.isEmpty
                  ? Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 15),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    "No complaints submitted yet.",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
                  : Column(
                children: complaints.map((complaint) {
                  return Card(
                    margin: const EdgeInsets.only(top: 10),
                    child: ListTile(
                      title: Text(complaint.category),
                      subtitle: Text(complaint.location),
                      trailing: Text(complaint.status),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "How it works",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            const _StepRow(
              step: "1",
              text: "Pick a category and describe the issue.",
            ),
            const _StepRow(
              step: "2",
              text: "Add your location (GPS or manual) and an optional photo.",
            ),
            const _StepRow(
              step: "3",
              text: "Submit and save your reference ID for follow-up.",
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: iconColor.withValues(alpha: 0.12),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String step;
  final String text;

  const _StepRow({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Colors.grey.shade200,
            child: Text(
              step,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
