import 'package:flutter/material.dart';

import '../../services/role_service.dart';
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
  bool isAdmin = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await RoleService.getCurrentUserRole();

    if (!mounted) return;

    setState(() {
      isAdmin = role == "admin" || role == "super_admin";
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const ProfileHeader(),

            // Temporary debug card

            const CitizenImpactCard(),

            ProfileMenuCard(
              isAdmin: isAdmin,
            ),

            const SettingsCard(),

            const SupportCard(),

            const LogoutButton(),

            const ProfileFooter(),
          ],
        ),
      ),
    );
  }
}