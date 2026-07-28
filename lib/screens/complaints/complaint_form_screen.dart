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
  State<ComplaintFormScreen> createState() => _ComplaintFormScreenState();
}

class _ComplaintFormScreenState extends State<ComplaintFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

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
    setState(() => _isLocating = true);

    try {
      final address = await LocationService().getCurrentAddress();
      if (!mounted) return;
      locationController.text = address;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().contains('Permission')
                ? "Location permission is required."
                : "Could not detect location. Enter it manually.",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  Future<void> submitComplaint() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    final complaint = Complaint(
      id: ComplaintService.generateId(),
      category: widget.category,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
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

      final saved = context.read<ComplaintService>().findById(complaint.id);
      if (saved == null) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ComplaintSuccessScreen(complaint: saved),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not save complaint: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Report ${widget.category}"),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ComplaintHeader(),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.category,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.category,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              const SizedBox(height: 15),

              const SizedBox(height: 30),

              ComplaintTextField(
                controller: titleController,
                label: "Complaint Title",
                icon: Icons.title,
              ),

              const SizedBox(height: 20),

              ComplaintTextField(
                controller: descriptionController,
                label: "Description",
                icon: Icons.description,
                maxLines: 4,
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Location",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isLocating ? null : _useCurrentLocation,
                    icon: _isLocating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location, size: 18),
                    label: Text(_isLocating ? "Locating..." : "Use GPS"),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              ComplaintTextField(
                controller: locationController,
                label: "Address or landmark",
                icon: Icons.location_on,
              ),

              const SizedBox(height: 24),

              const Text(
                "Photo (optional)",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              ImagePickerCard(
                onImageSelected: (file) {
                  setState(() {
                    complaintImage = file;
                  });
                },
              ),

              const SizedBox(height: 35),

              SubmitButton(
                onPressed: _isSubmitting ? () {} : submitComplaint,
                label: _isSubmitting ? "Submitting..." : "Submit Complaint",
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
