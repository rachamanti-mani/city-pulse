import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/user_service.dart';
import 'widgets/citizen_impact_card.dart';
import 'widgets/logout_button.dart';
import 'widgets/profile_footer.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_menu_card.dart';
import 'widgets/settings_card.dart';
import 'widgets/support_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _impactRefreshKey = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _impactRefreshKey++;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: StreamBuilder<UserModel>(
        stream: UserService.instance.getCurrentUserStream(),        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final user = snapshot.data!;

          final isAdmin =
              user.role == "admin" || user.role == "super_admin";

          return SingleChildScrollView(
            child: Column(
              children: [
                const ProfileHeader(),

                CitizenImpactCard(
                  refreshKey: _impactRefreshKey,
                ),

                ProfileMenuCard(
                  isAdmin: isAdmin,
                ),

                const SettingsCard(),

                const SupportCard(),

                const LogoutButton(),

                const ProfileFooter(),
              ],
            ),
          );
        },
      ),
    );
  }
}