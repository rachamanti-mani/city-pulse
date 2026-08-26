import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../services/user_service.dart';

import 'dart:io';

import 'package:image_picker/image_picker.dart';

import '../../../services/profile_image_service.dart';

class AccountInformationScreen extends StatefulWidget {
  const AccountInformationScreen({super.key});

  @override
  State<AccountInformationScreen> createState() =>
      _AccountInformationScreenState();
}

class _AccountInformationScreenState
    extends State<AccountInformationScreen> {

  final UserService _userService = UserService.instance;final ProfileImageService _profileImageService = ProfileImageService();

final ImagePicker _picker = ImagePicker();
final _formKey = GlobalKey<FormState>();

final _nameController = TextEditingController();
final _emailController = TextEditingController();
final _phoneController = TextEditingController();
final _cityController = TextEditingController();

UserModel? user;

bool isLoading = true;

@override
void initState() {
super.initState();
loadUser();
}

Future<void> loadUser() async {
  final data = await _userService.getCurrentUser();

  user = data;

  _nameController.text = data.fullName;
  _emailController.text = data.email;
  _phoneController.text = data.phone;
  _cityController.text = data.city;

  setState(() {
    isLoading = false;
  });
}

Future<void> pickImage(ImageSource source) async {
  final XFile? image = await _picker.pickImage(
    source: source,
    imageQuality: 70,
  );

  if (image == null) return;

  try {
    await _profileImageService.uploadProfileImage(
      File(image.path),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile picture updated successfully"),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
        backgroundColor: Colors.red,
      ),
    );
  }
}

@override
void dispose() {
  _nameController.dispose();
  _emailController.dispose();
  _phoneController.dispose();
  _cityController.dispose();
  super.dispose();
}

InputDecoration decoration(String label) {
return InputDecoration(
labelText: label,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
),
);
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
      title: const Text("Account Information"),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          children: [

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 20,
                ),
                child: Column(
                  children: [

                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [

                        const CircleAvatar(
                          radius: 50,
                          backgroundColor: Color(0xFFE3F2FD),
                          child: Icon(
                            Icons.person,
                            size: 55,
                            color: Color(0xFF1565C0),
                          ),
                        ),

                        Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (_) {
                                  return SafeArea(
                                    child: Wrap(
                                      children: [

                                        ListTile(
                                          leading: const Icon(Icons.camera_alt),
                                          title: const Text("Camera"),
                                          onTap: () {
                                            Navigator.pop(context);
                                            pickImage(ImageSource.camera);
                                          },
                                        ),

                                        ListTile(
                                          leading: const Icon(Icons.photo),
                                          title: const Text("Gallery"),
                                          onTap: () {
                                            Navigator.pop(context);
                                            pickImage(ImageSource.gallery);
                                          },
                                        ),

                                        ListTile(
                                          leading: const Icon(Icons.close),
                                          title: const Text("Cancel"),
                                          onTap: () => Navigator.pop(context),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Text(
                      user!.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      "Citizen of ${user!.city}",
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [

                    TextFormField(
                      controller: _nameController,
                      decoration: decoration("Full Name"),
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _emailController,
                      readOnly: true,
                      decoration: decoration("Email"),
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: decoration("Phone Number"),
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _cityController,
                      decoration: decoration("City"),
                    ),

                    const SizedBox(height: 20),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.workspace_premium,
                        color: Colors.amber,
                      ),
                      title: const Text("Reputation"),
                      trailing: Text(
                        "${user!.reputation}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const Divider(),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.calendar_today,
                        color: Colors.blue,
                      ),
                      title: const Text("Member Since"),
                      trailing: const Text(
                        "City Pulse Member",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text(
                          "Save Changes",
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(14),
                          ),
                        ),onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;

                        try {
                          await _userService.updateUser(
                            fullName: _nameController.text.trim(),
                            phone: _phoneController.text.trim(),
                            city: _cityController.text.trim(),
                          );

                          if (!mounted) return;

                          setState(() {
                            user = UserModel(
                              fullName: _nameController.text.trim(),
                              email: user!.email,
                              phone: _phoneController.text.trim(),
                              city: _cityController.text.trim(),
                              reputation: user!.reputation,
                              role: user!.role,
                            );
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("✅ Profile updated successfully"),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}