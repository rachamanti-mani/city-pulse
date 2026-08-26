import 'package:flutter/material.dart';

class ChangeRoleDialog extends StatefulWidget {
  final String userId;
  final String currentRole;

  const ChangeRoleDialog({
    super.key,
    required this.userId,
    required this.currentRole,
  });

  @override
  State<ChangeRoleDialog> createState() => _ChangeRoleDialogState();
}

class _ChangeRoleDialogState extends State<ChangeRoleDialog> {
  late String selectedRole;

  @override
  void initState() {
    super.initState();
    selectedRole = widget.currentRole;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Change User Role"),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Text(
            "Current Role: ${widget.currentRole}",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          RadioListTile<String>(
            value: "citizen",
            groupValue: selectedRole,
            title: const Text("👤 Citizen"),
            onChanged: (value) {
              setState(() {
                selectedRole = value!;
              });
            },
          ),

          RadioListTile<String>(
            value: "admin",
            groupValue: selectedRole,
            title: const Text("🛡️ Administrator"),
            onChanged: (value) {
              setState(() {
                selectedRole = value!;
              });
            },
          ),
        ],
      ),

      actions: [

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("Cancel"),
        ),

        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}