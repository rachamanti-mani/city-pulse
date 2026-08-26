import 'package:flutter/material.dart';
import '../pages/account_information_screen.dart';
import '../pages/about_city_pulse_screen.dart';
import '../pages/contact_us_screen.dart';
import '../pages/privacy_policy_screen.dart';

class SupportCard extends StatelessWidget {
  const SupportCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(

        children: [
          _buildItem(
            Icons.person,
            "Account Information",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountInformationScreen(),
                ),
              );
            },
          ),

          _buildItem(
            Icons.info_outline,
            "About City Pulse",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AboutCityPulseScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1),

          _buildItem(
            Icons.email_outlined,
            "Contact Us",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContactUsScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1),

          _buildItem(
            Icons.privacy_tip_outlined,
            "Privacy Policy",
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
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