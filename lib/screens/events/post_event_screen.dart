import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/location_service.dart';
import '../../services/event_image_service.dart';
import '../../services/admin_settings_service.dart';

class PostEventScreen extends StatefulWidget {
  final String? editEventId;

  const PostEventScreen({
    super.key,
    this.editEventId,
  });

  @override
  State<PostEventScreen> createState() => _PostEventScreenState();
}

class _PostEventScreenState extends State<PostEventScreen> {
  bool _isCheckingSettings = true;
  bool _eventSubmissionsEnabled = true;

  bool _requireTitle = true;
  bool _requireDescription = true;
  int _minimumDescriptionLength = 40;
  bool _requireLocation = true;
  bool _requireImage = true;
  bool _allowExternalLinks = false;

  bool get _isEditMode => widget.editEventId != null;
  bool _containsExternalLink(String text) {
    final urlPattern = RegExp(
      r'(https?:\/\/|www\.)\S+',
      caseSensitive: false,
    );

    return urlPattern.hasMatch(text);
  }
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _externalLinkController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _picker = ImagePicker();

  final List<File> _images = [];
  final List<String> _existingImageUrls = [];
  final EventImageService _imageService = EventImageService();

  String? _selectedCategory;

  final List<String> _categories = [
    'Government',
    'Education',
    'Sports',
    'Cultural',
    'Entertainment',
    'Job Fair',
    'Health Camp',
    'Religious',
    'Technology',
    'Other',
  ];

  DateTime? _eventDate;
  TimeOfDay? _eventTime;
  Future<void> _checkEventSubmissionSetting() async {
    try {
      final service = AdminSettingsService.instance;

      final enabled =
      await service.canSubmitEvent();

      final requireTitle =
      await service.getRequireTitle();

      final requireDescription =
      await service.getRequireDescription();

      final minimumDescriptionLength =
      await service.getMinimumDescriptionLength();

      final requireLocation =
      await service.getRequireLocation();

      final requireImage =
      await service.getRequireImage();

      final allowExternalLinks =
      await service.getAllowExternalLinks();

      if (!mounted) return;

      setState(() {
        _eventSubmissionsEnabled = enabled;

        _requireTitle = requireTitle;
        _requireDescription = requireDescription;
        _minimumDescriptionLength =
            minimumDescriptionLength;

        _requireLocation = requireLocation;
        _requireImage = requireImage;
        _allowExternalLinks = allowExternalLinks;

        _isCheckingSettings = false;
      });

      if (!enabled) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Event submissions are currently unavailable.',
              ),
            ),
          );

          Navigator.pop(context);
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isCheckingSettings = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load submission settings: $e',
          ),
        ),
      );
    }
  }
  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      _loadEventForEditing();
    } else {
      _checkEventSubmissionSetting();
    }
  }
  Future<void> _loadEventForEditing() async {
    try {
      final doc = await _firestore
          .collection('city_events')
          .doc(widget.editEventId!)
          .get();

      if (!mounted) return;

      if (!doc.exists || doc.data() == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event could not be found.'),
          ),
        );

        Navigator.pop(context);
        return;
      }

      final data = doc.data()!;

      final eventDateTimestamp = data['eventDate'];

      DateTime? eventDate;

      if (eventDateTimestamp is Timestamp) {
        eventDate = eventDateTimestamp.toDate();
      }

      setState(() {
        _titleController.text =
            data['title']?.toString() ?? '';

        _descriptionController.text =
            data['description']?.toString() ?? '';

        _locationController.text =
            data['location']?.toString() ?? '';

        _selectedCategory =
            data['category']?.toString();

        _eventDate = eventDate;

        if (eventDate != null) {
          _eventTime = TimeOfDay(
            hour: eventDate.hour,
            minute: eventDate.minute,
          );
        }

        _isCheckingSettings = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isCheckingSettings = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load event: $e'),
        ),
      );
    }
  }
  Future<void> _getCurrentLocation() async {
    try {
      String location = await LocationService().getCurrentAddress();

      setState(() {
        _locationController.text = location;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Unable to get location: $e"),
        ),
      );
    }
  }
  Future<void> _pickImages() async {
    if (_images.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Maximum 5 images allowed"),
        ),
      );
      return;
    }

    final pickedImages = await _picker.pickMultiImage(
      imageQuality: 75,
    );

    if (pickedImages.isEmpty) return;

    setState(() {
      for (final image in pickedImages) {
        if (_images.length < 5) {
          _images.add(File(image.path));
        }
      }
    });
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> submitEvent() async {
    final enabled =
    await AdminSettingsService.instance
        .canSubmitEvent();

    if (!enabled) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Event submissions are currently unavailable.',
          ),
        ),
      );

      Navigator.pop(context);
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    if (_requireImage &&
        _images.isEmpty &&
        _existingImageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please add at least one image.',
          ),
        ),
      );
      return;
    }
    if (!_allowExternalLinks) {
      final combinedText =
          '${_titleController.text} '
          '${_descriptionController.text}';

      if (_containsExternalLink(combinedText)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'External links are not allowed in event submissions.',
            ),
          ),
        );
        return;
      }
    }
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a category"),
        ),
      );
      return;
    }

    if (_eventDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select event date"),
        ),
      );
      return;
    }

    if (_eventTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select event time"),
        ),
      );
      return;
    }

    final eventDateTime = DateTime(
      _eventDate!.year,
      _eventDate!.month,
      _eventDate!.day,
      _eventTime!.hour,
      _eventTime!.minute,
    );
    final requireApproval =
    await AdminSettingsService.instance
        .getRequireAdminApproval();

// Upload selected event images
    List<String> imageUrls = [];

    if (_images.isNotEmpty) {
      imageUrls = await _imageService.uploadImages(_images);
    }

    final externalLink =
    _externalLinkController.text.trim();

    final eventData = {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'category': _selectedCategory,
      'location': _locationController.text.trim(),
      'eventDate': Timestamp.fromDate(eventDateTime),
      'imageUrls': imageUrls,
      'externalLink':
      externalLink.isEmpty ? null : externalLink,
    };

    if (_isEditMode) {
      await _firestore
          .collection('city_events')
          .doc(widget.editEventId!)
          .update({
        ...eventData,

        // Edited contribution must go through review again.
        'status': 'pending',

        // Clear previous moderation information if present.
        'approvedAt': null,
        'approvedBy': null,
        'rejectionReason': null,

        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      final requireApproval =
      await AdminSettingsService.instance
          .getRequireAdminApproval();

      await _firestore.collection('city_events').add({
        ...eventData,

        'userId': _auth.currentUser?.uid,

        'likes': 0,
        'views': 0,

        'status': requireApproval
            ? 'pending'
            : 'approved',

        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditMode
              ? "Event updated successfully and sent for review."
              : "Event submitted successfully!",
        ),
      ),
    );

    Navigator.pop(context);
  }
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _externalLinkController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Post Event"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Event Images",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _images.length) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 32),
                              SizedBox(height: 8),
                              Text("Add"),
                            ],
                          ),
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              _images[index],
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 16,
                          child: InkWell(
                            onTap: () => _removeImage(index),
                            child: const CircleAvatar(
                              radius: 11,
                              backgroundColor: Colors.red,
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                "Event Title",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: "Enter event title",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (!_requireTitle) {
                    return null;
                  }

                  if (value == null || value.trim().isEmpty) {
                    return "Please enter event title";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              const Text(
                "Description",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "Describe the event...",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  final description = value?.trim() ?? '';

                  if (!_requireDescription &&
                      description.isEmpty) {
                    return null;
                  }

                  if (_requireDescription &&
                      description.isEmpty) {
                    return "Please enter event description";
                  }

                  if (_requireDescription &&
                      description.length < _minimumDescriptionLength) {
                    return 'Description must contain at least '
                        '$_minimumDescriptionLength characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),
// ================= Category =================

              const Text(
                "Category",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                hint: const Text("Select Category"),
                items: _categories
                    .map(
                      (category) => DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),
              // ================= Event Date =================

              const Text(
                "Event Date",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2035),
                  );

                  if (pickedDate != null) {
                    setState(() {
                      _eventDate = pickedDate;
                    });
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _eventDate == null
                        ? "Select Event Date"
                        : "${_eventDate!.day}/${_eventDate!.month}/${_eventDate!.year}",
                  ),
                ),
              ),
              // ================= Event Time =================

              const Text(
                "Event Time",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              InkWell(
                onTap: () async {
                  final pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );

                  if (pickedTime != null) {
                    setState(() {
                      _eventTime = pickedTime;
                    });
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _eventTime == null
                        ? "Select Event Time"
                        : _eventTime!.format(context),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const SizedBox(height: 20),

              const SizedBox(height: 20),
              const Text(
                "Event Location",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_allowExternalLinks) ...[
                const SizedBox(height: 20),

                const Text(
                  "External Link (Optional)",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _externalLinkController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: "https://example.com",
                    prefixIcon: const Icon(Icons.link),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final link = value?.trim() ?? '';

                    if (link.isEmpty) {
                      return null;
                    }

                    final urlPattern = RegExp(
                      r'^(https?:\/\/|www\.)\S+$',
                      caseSensitive: false,
                    );

                    if (!urlPattern.hasMatch(link)) {
                      return "Please enter a valid external link";
                    }

                    return null;
                  },
                ),
              ],
              const SizedBox(height: 8),

              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  hintText: "Enter event location",
                  prefixIcon: const Icon(Icons.location_on),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (!_requireLocation) {
                    return null;
                  }

                  if (value == null || value.trim().isEmpty) {
                    return "Please enter event location";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: _getCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: const Text("Use Current Location"),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await submitEvent();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "Submit for Review",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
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