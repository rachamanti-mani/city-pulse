import 'package:flutter/material.dart';

class UserDetailsScreen extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const UserDetailsScreen({
    super.key,
    required this.userId,
    required this.userData,
  });

  Widget infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        subtitle: Text(
          value.isEmpty ? "Not Available" : value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String roleText(String role) {
    switch (role) {
      case "super_admin":
        return "👑 Super Administrator";
      case "admin":
        return "🛡️ Administrator";
      default:
        return "👤 Citizen";
    }
  }

  @override
  Widget build(BuildContext context) {
    final role =
    (userData["role"] ?? "citizen").toString().trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text("User Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const CircleAvatar(
              radius: 45,
              child: Icon(
                Icons.person,
                size: 50,
              ),
            ),

            const SizedBox(height: 20),

            infoTile(
              icon: Icons.person,
              title: "Full Name",
              value: userData["fullName"] ?? "",
            ),

            infoTile(
              icon: Icons.email,
              title: "Email",
              value: userData["email"] ?? "",
            ),

            infoTile(
              icon: Icons.phone,
              title: "Phone",
              value: userData["phone"] ?? "",
            ),

            infoTile(
              icon: Icons.location_city,
              title: "City",
              value: userData["city"] ?? "",
            ),

            infoTile(
              icon: Icons.workspace_premium,
              title: "Role",
              value: roleText(role),
            ),

            infoTile(
              icon: Icons.star,
              title: "Reputation",
              value: "${userData["reputation"] ?? 0}",
            ),
          ],
        ),
      ),
    );
  }
}