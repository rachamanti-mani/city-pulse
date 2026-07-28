import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UserDetailsScreen extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const UserDetailsScreen({
    super.key,
    required this.userId,
    required this.userData,
  });

  @override
  State<UserDetailsScreen> createState() =>
      _UserDetailsScreenState();
}

class _UserDetailsScreenState
    extends State<UserDetailsScreen> {
  late String selectedRole;

  final List<String> roles = [
    "citizen",
    "admin",
    "super_admin",
  ];

  @override
  void initState() {
    super.initState();
    selectedRole =
        widget.userData["role"] ?? "citizen";
  }

  Future<void> _saveRole() async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(widget.userId)
        .update({
      "role": selectedRole,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Role Updated Successfully"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            ListTile(
              leading: const Icon(Icons.person),
              title: Text(widget.userData["name"] ?? ""),
            ),

            ListTile(
              leading: const Icon(Icons.email),
              title: Text(widget.userData["email"] ?? ""),
            ),

            const SizedBox(height: 30),

            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: const InputDecoration(
                labelText: "User Role",
                border: OutlineInputBorder(),
              ),
              items: roles.map((role) {
                return DropdownMenuItem(
                  value: role,
                  child: Text(role),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedRole = value!;
                });
              },
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveRole,
                child: const Text("Save Role"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}