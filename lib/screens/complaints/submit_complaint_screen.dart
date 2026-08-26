import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/location_service.dart';

class SubmitComplaintScreen extends StatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  State<SubmitComplaintScreen> createState() =>
      _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState
    extends State<SubmitComplaintScreen> {

final _titleController = TextEditingController();
final _descriptionController = TextEditingController();
final _locationController = TextEditingController();

final FirebaseFirestore _firestore =
FirebaseFirestore.instance;

final FirebaseAuth _auth =
FirebaseAuth.instance;

final ImagePicker _picker = ImagePicker();

File? complaintImage;

bool _isSubmitting = false;
bool _isLocating = false;

String category = "Road";
String priority = "Medium";

final List<String> categories = [
"Road",
"Water",
"Electricity",
"Garbage",
"Street Lights",
"Drainage",
"Other",
];

@override
void dispose() {
_titleController.dispose();
_descriptionController.dispose();
_locationController.dispose();
super.dispose();
}

Future<void> _pickImage() async {
final picked = await _picker.pickImage(
source: ImageSource.gallery,
imageQuality: 75,
);

if (picked == null) return;

setState(() {
complaintImage = File(picked.path);
});
}

Future<void> _useCurrentLocation() async {
setState(() {
_isLocating = true;
});

try {
final address =
await LocationService().getCurrentAddress();

if (!mounted) return;

_locationController.text = address;
} catch (_) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Unable to detect location",
),
),
);
} finally {
if (mounted) {
setState(() {
_isLocating = false;
});
}
}
}

Future<void> submitComplaint() async {

if (_titleController.text.trim().isEmpty ||
_descriptionController.text.trim().isEmpty ||
_locationController.text.trim().isEmpty) {

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text("Please fill all fields"),
),
);

return;
}

setState(() {
_isSubmitting = true;
});

try {

await _firestore.collection("complaints").add({

"title": _titleController.text.trim(),

"description":
_descriptionController.text.trim(),

"location":
_locationController.text.trim(),

"category": category,

"priority": priority,

// Firebase Storage upload will be added later
"imagePath": "",

"status": "pending",

"likes": 0,

"views": 0,

"userId": _auth.currentUser!.uid,

"timestamp": FieldValue.serverTimestamp(),

});

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
backgroundColor: Colors.green,
content: Text(
"Complaint Submitted Successfully",
),
),
);

Navigator.pop(context);

} catch (e) {

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
e.toString(),
),
),
);

} finally {

if (mounted) {
setState(() {
_isSubmitting = false;
});
}

}
}

@override
Widget build(BuildContext context) {

return Scaffold(
appBar: AppBar(
title: const Text("Report Complaint"),
),

body: SingleChildScrollView(
padding: const EdgeInsets.all(16),

child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,

children: [

// ================= IMAGE =================

const Text(
"Complaint Photo",
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

GestureDetector(
onTap: _pickImage,

child: Container(
height: 180,
width: double.infinity,

decoration: BoxDecoration(
color: Colors.grey.shade100,
borderRadius:
BorderRadius.circular(16),

border: Border.all(
color: Colors.grey.shade300,
),
),

child: complaintImage == null
? const Column(
mainAxisAlignment:
MainAxisAlignment.center,
children: [

Icon(
Icons.add_a_photo,
size: 45,
),

SizedBox(height: 12),

Text(
"Tap to select image",
),

],
)
: ClipRRect(
borderRadius:
BorderRadius.circular(16),

child: Image.file(
complaintImage!,
fit: BoxFit.cover,
),
),
),
),

const SizedBox(height: 25),
  // ================= TITLE =================

  TextField(
    controller: _titleController,
    decoration: InputDecoration(
      labelText: "Complaint Title",
      hintText: "Enter complaint title",
      prefixIcon: const Icon(Icons.title),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  ),

  const SizedBox(height: 20),

  // ================= CATEGORY =================

  DropdownButtonFormField<String>(
    initialValue: category,
    decoration: InputDecoration(
      labelText: "Category",
      prefixIcon: const Icon(Icons.category),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    items: categories
        .map(
          (item) => DropdownMenuItem(
        value: item,
        child: Text(item),
      ),
    )
        .toList(),
    onChanged: (value) {
      setState(() {
        category = value!;
      });
    },
  ),

  const SizedBox(height: 20),

  // ================= DESCRIPTION =================

  TextField(
    controller: _descriptionController,
    maxLines: 5,
    decoration: InputDecoration(
      labelText: "Description",
      hintText: "Describe the issue clearly...",
      prefixIcon: const Icon(Icons.description),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  ),

  const SizedBox(height: 20),

  // ================= LOCATION =================

  TextField(
    controller: _locationController,
    decoration: InputDecoration(
      labelText: "Location",
      hintText: "Enter address or landmark",
      prefixIcon: const Icon(Icons.location_on),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  ),

  const SizedBox(height: 12),

  SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed:
      _isLocating ? null : _useCurrentLocation,
      icon: _isLocating
          ? const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
        ),
      )
          : const Icon(Icons.my_location),
      label: Text(
        _isLocating
            ? "Detecting Location..."
            : "Use Current Location",
      ),
    ),
  ),

  const SizedBox(height: 20),

  // ================= PRIORITY =================

  DropdownButtonFormField<String>(
    initialValue: priority,
    decoration: InputDecoration(
      labelText: "Priority",
      prefixIcon: const Icon(Icons.priority_high),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    items: const [
      DropdownMenuItem(
        value: "Low",
        child: Text("🟢 Low"),
      ),
      DropdownMenuItem(
        value: "Medium",
        child: Text("🟡 Medium"),
      ),
      DropdownMenuItem(
        value: "High",
        child: Text("🔴 High"),
      ),
    ],
    onChanged: (value) {
      setState(() {
        priority = value!;
      });
    },
  ),

  const SizedBox(height: 25),

  // ================= TIPS =================

  Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.amber.shade50,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Colors.amber.shade300,
      ),
    ),
    child: const Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.lightbulb,
              color: Colors.orange,
            ),
            SizedBox(width: 8),
            Text(
              "Helpful Tips",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Text("• Add a clear complaint photo"),
        Text("• Mention nearby landmarks"),
        Text("• Describe the issue clearly"),
        Text("• Use current location if possible"),
      ],
    ),
  ),

  const SizedBox(height: 30),

  SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton.icon(
      onPressed:
      _isSubmitting ? null : submitComplaint,
      icon: _isSubmitting
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      )
          : const Icon(Icons.report),
      label: Text(
        _isSubmitting
            ? "Submitting..."
            : "Submit for Review",
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
      ),
    ),
  ),

  const SizedBox(height: 40),
],
),
),
);
}
}
