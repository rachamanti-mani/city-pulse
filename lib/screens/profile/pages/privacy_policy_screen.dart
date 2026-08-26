import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.privacy_tip_outlined,
                      size: 50,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Privacy Policy",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "City Pulse",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _PolicySection(
              title: "1. Introduction",
              text:
              "City Pulse is a smart city companion application "
                  "designed to provide city information, navigation, "
                  "alerts, exploration and citizen-oriented services. "
                  "We respect your privacy and aim to handle information "
                  "responsibly.",
            ),

            _PolicySection(
              title: "2. Information You Provide",
              text:
              "Depending on the features you use, you may provide "
                  "information such as account details, complaints, "
                  "feedback or other information submitted through the "
                  "application.",
            ),

            _PolicySection(
              title: "3. Location Information",
              text:
              "City Pulse may use your device location when a feature "
                  "requires location-based information, such as showing "
                  "nearby places or providing location-aware city "
                  "information. You can control location permission "
                  "through your device settings.",
            ),

            _PolicySection(
              title: "4. How Information Is Used",
              text:
              "Information provided through City Pulse is intended "
                  "to support the application's features and improve "
                  "the experience provided to users. We do not intend "
                  "to use submitted information for purposes unrelated "
                  "to the services of the application.",
            ),

            _PolicySection(
              title: "5. Complaints and Submissions",
              text:
              "Information submitted through citizen services, "
                  "complaints or feedback may be processed so that the "
                  "corresponding service or request can be handled.",
            ),

            _PolicySection(
              title: "6. Notifications",
              text:
              "City Pulse may use notifications to provide relevant "
                  "alerts, updates and service-related information. "
                  "Notification permissions can be controlled through "
                  "your device settings.",
            ),

            _PolicySection(
              title: "7. Third-Party Services",
              text:
              "Some City Pulse features may depend on third-party "
                  "services such as maps, authentication, cloud services "
                  "or other APIs. Information handled by those services "
                  "may also be subject to their respective privacy "
                  "policies and terms.",
            ),

            _PolicySection(
              title: "8. Data Security",
              text:
              "We aim to use reasonable measures to protect "
                  "information associated with City Pulse. However, "
                  "no internet-based service can guarantee absolute "
                  "security.",
            ),

            _PolicySection(
              title: "9. Your Choices",
              text:
              "You can manage permissions such as location and "
                  "notifications through your device settings. You can "
                  "also choose what information you submit through "
                  "features of the application.",
            ),

            _PolicySection(
              title: "10. Changes to This Policy",
              text:
              "This Privacy Policy may be updated as City Pulse "
                  "features and services develop. Any updated version "
                  "will be made available through the application.",
            ),

            _PolicySection(
              title: "11. Contact",
              text:
              "If you have questions about this Privacy Policy or "
                  "the handling of information within City Pulse, please "
                  "use the Contact Us section of the application.",
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                "City Pulse • Version 1.0.0",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String text;

  const _PolicySection({
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}