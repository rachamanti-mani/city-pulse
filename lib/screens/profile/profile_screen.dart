import 'package:flutter/material.dart';

import 'widgets/profile_header.dart';
import 'widgets/profile_menu_card.dart';
import 'widgets/settings_card.dart';
import 'widgets/support_card.dart';
import 'widgets/logout_button.dart';
import 'widgets/profile_footer.dart';
import 'widgets/citizen_impact_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: const SingleChildScrollView(
        child: Column(
          children: [
            ProfileHeader(),

            CitizenImpactCard(),

            ProfileMenuCard(),

            SettingsCard(),

            SupportCard(),

            LogoutButton(),

            ProfileFooter(),
          ],
        ),
      ),
    );
  }
}