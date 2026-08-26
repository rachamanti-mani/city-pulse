import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/complaint.dart';
import '../../services/complaint_service.dart';
import '../../services/location_service.dart';

import 'complaint_success_screen.dart';
import 'widgets/complaint_header.dart';
import 'widgets/complaint_text_field.dart';
import 'widgets/submit_button.dart';
import 'widgets/image_picker_card.dart';

class ComplaintFormScreen extends StatefulWidget {
  final String category;

  const ComplaintFormScreen({
    super.key,
    required this.category,
  });

  @override
  State<ComplaintFormScreen> createState() =>
      _ComplaintFormScreenState();
}

class _ComplaintFormScreenState
    extends State<ComplaintFormScreen> {
final _formKey = GlobalKey<FormState>();

final titleController = TextEditingController();

final descriptionController =
TextEditingController();

final locationController =
TextEditingController();

File? complaintImage;

bool _isSubmitting = false;

bool _isLocating = false;

@override
void dispose() {
titleController.dispose();
descriptionController.dispose();
locationController.dispose();

super.dispose();
}

Future<void> _useCurrentLocation() async {
setState(() {
_isLocating = true;
});

try {
final address =
await LocationService().getCurrentAddress();

if (!mounted) return;

locationController.text = address;
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
e.toString().contains("Permission")
? "Location permission required."
: "Unable to detect location.",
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
if (!_formKey.currentState!.validate()) {
return;
}

setState(() {
_isSubmitting = true;
});

final complaint = Complaint(
id: ComplaintService.generateId(),
category: widget.category,
title: titleController.text.trim(),
description:
descriptionController.text.trim(),
location: locationController.text.trim(),
status: "Submitted",
date: DateTime.now(),
);

try {
await context.read<ComplaintService>().add(
complaint,
imageFile: complaintImage,
);

if (!mounted) return;

final saved =
context.read<ComplaintService>().findById(
complaint.id,
);

if (saved == null) return;

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) =>
ComplaintSuccessScreen(
complaint: saved,
),
),
);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
"Could not save complaint: $e",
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
title: const Text("Test Complaint Form"),
),
body: Form(
key: _formKey,
child: SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [

// ================= HEADER =================

const ComplaintHeader(),

const SizedBox(height: 24),

// ================= IMAGES =================

const Text(
"Complaint Photo",
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

ImagePickerCard(
onImageSelected: (file) {
setState(() {
complaintImage = file;
});
},
),

const SizedBox(height: 25),

// ================= CATEGORY =================

const Text(
"Complaint Category",
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 8),

Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(
horizontal: 16,
vertical: 18,
),
decoration: BoxDecoration(
color: Colors.grey.shade100,
borderRadius: BorderRadius.circular(16),
),
child: Row(
children: [
const Icon(
Icons.category,
color: Colors.red,
),
const SizedBox(width: 12),
Expanded(
child: Text(
widget.category,
style: const TextStyle(
fontSize: 16,
fontWeight: FontWeight.w600,
),
),
),
],
),
),

const SizedBox(height: 30),

// ================= TITLE =================

ComplaintTextField(
controller: titleController,
label: "Complaint Title",
icon: Icons.title,
),

const SizedBox(height: 20),

// ================= DESCRIPTION =================

ComplaintTextField(
controller: descriptionController,
label: "Description",
icon: Icons.description,
maxLines: 5,
),

const SizedBox(height: 30),
  // ================= LOCATION =================

  Row(
    children: [
      Expanded(
        child: Text(
          "Complaint Location",
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  ),

  const SizedBox(height: 10),

  ComplaintTextField(
    controller: locationController,
    label: "Address / Landmark",
    icon: Icons.location_on,
  ),

  const SizedBox(height: 12),

  SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed:
      _isLocating ? null : _useCurrentLocation,
      icon: _isLocating
          ? const SizedBox(
        height: 18,
        width: 18,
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

  const SizedBox(height: 30),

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
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Text("• Add a clear photo"),
        SizedBox(height: 6),
        Text("• Mention nearby landmarks"),
        SizedBox(height: 6),
        Text("• Explain the issue clearly"),
        SizedBox(height: 6),
        Text("• Use your current location"),
      ],
    ),
  ),

  const SizedBox(height: 35),

  // ================= SUBMIT =================

  SubmitButton(
    onPressed: _isSubmitting
        ? () {}
        : submitComplaint,
    label: _isSubmitting
        ? "Submitting..."
        : "Submit for Review",
  ),

  const SizedBox(height: 40),
],
),
),
),
);
}
}