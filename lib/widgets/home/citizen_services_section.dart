import 'package:flutter/material.dart';

import '../../screens/complaints/complaint_screen.dart';

class CitizenServicesSection extends StatelessWidget {
  const CitizenServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Row(
              children: [
                Icon(
                  Icons.account_balance,
                  color: Colors.blue,
                  size: 26,
                ),
                SizedBox(width: 8),
                Text(
                  "Citizen Services",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Colors.orange,
                child: Icon(
                  Icons.report_problem,
                  color: Colors.white,
                ),
              ),
              title: const Text(
                "Complaints",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                "Report civic issues in your city",
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 18,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ComplaintScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}