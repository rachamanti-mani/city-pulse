import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../services/location_service.dart';
import '../../services/user_service.dart';
import '../../services/admin_settings_service.dart';
import '../../services/news_image_service.dart';

import '../../../features/news/models/news_model.dart';
import '../../../features/news/models/news_status.dart';
import '../../../features/news/services/news_service.dart';

class PostNewsScreen extends StatefulWidget {
  final String? editNewsId;

  const PostNewsScreen({
    super.key,
    this.editNewsId,
  });

  @override
  State<PostNewsScreen> createState() => _PostNewsScreenState();
}

class _PostNewsScreenState extends State<PostNewsScreen> {
  bool _isCheckingSettings = true;
  bool _newsSubmissionsEnabled = true;

  bool _requireTitle = true;
  bool _requireDescription = true;
  int _minimumDescriptionLength = 50;
  bool _requireLocation = true;
  bool _requireImage = true;
  bool _allowExternalLinks = false;
  bool _containsExternalLink(String text) {
    final urlPattern = RegExp(
      r'(https?:\/\/|www\.)\S+',
      caseSensitive: false,
    );

    return urlPattern.hasMatch(text);
  }
  bool get _isEditMode => widget.editNewsId != null;
final _formKey = GlobalKey<FormState>();

final _titleController = TextEditingController();
final _descriptionController = TextEditingController();
final _locationController = TextEditingController();

final ImagePicker _picker = ImagePicker();

final List<File> _images = [];
  final NewsImageService _imageService = NewsImageService();
final Uuid _uuid = const Uuid();

String? _selectedCategory;

final List<String> _categories = [
'Traffic',
'Accident',
'Weather',
'Crime',
'Public Safety',
'Government',
'Infrastructure',
'Education',
'Health',
'Other',
];
  @override
  void initState() {
    super.initState();
    Future<void> _loadNewsForEditing() async {
      try {
        final news = await NewsService.instance.getNewsById(
          widget.editNewsId!,
        );

        if (!mounted) return;

        if (news == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('News could not be found.'),
            ),
          );

          Navigator.pop(context);
          return;
        }

        setState(() {
          _titleController.text = news.title;
          _descriptionController.text = news.description;
          _locationController.text = news.location;
          _selectedCategory = news.category;

          _isCheckingSettings = false;
        });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          _isCheckingSettings = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load news: $e'),
          ),
        );
      }
    }
    if (_isEditMode) {
      _loadNewsForEditing();
    } else {
      _checkNewsSubmissionSetting();
    }
  }
  Future<void> _checkNewsSubmissionSetting() async {
    try {
      final service = AdminSettingsService.instance;

      final enabled = await service.canSubmitNews();

      final requireTitle = await service.getRequireTitle();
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
        _newsSubmissionsEnabled = enabled;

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
                'News submissions are currently unavailable.',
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
void dispose() {
_titleController.dispose();
_descriptionController.dispose();
_locationController.dispose();
super.dispose();
}

Future<void> _getCurrentLocation() async {
try {
final location =
await LocationService().getCurrentAddress();

setState(() {
_locationController.text = location;
});
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
"Unable to get location: $e",
),
),
);
}
}

Future<void> _pickImages() async {
if (_images.length >= 5) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Maximum 5 images allowed",
),
),
);
return;
}

final pickedImages =
await _picker.pickMultiImage(
imageQuality: 75,
);

if (pickedImages.isEmpty) return;

setState(() {
for (final image in pickedImages) {
if (_images.length < 5) {
_images.add(
File(image.path),
);
}
}
});
}

void _removeImage(int index) {
setState(() {
_images.removeAt(index);
});
}

Future<void> submitNews() async {
  final enabled =
  await AdminSettingsService.instance
      .canSubmitNews();

if (!enabled) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
'News submissions are currently unavailable.',
),
),
);

Navigator.pop(context);
return;
}

if (!_formKey.currentState!.validate()) {
return;
}
  if (_requireImage && _images.isEmpty) {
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
            'External links are not allowed in news submissions.',
          ),
        ),
      );
      return;
    }
  }
if (_selectedCategory == null) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Please select a category",
),
),
);
return;
}

try {
final user =
await UserService.instance.getCurrentUser();

final requireApproval =
await AdminSettingsService.instance
    .getRequireAdminApproval();

final List<String> imageUrls = [];

if (_images.isNotEmpty) {
  imageUrls.addAll(
    await _imageService.uploadImages(_images),
  );
}

final news = NewsModel(
id: _uuid.v4(),

title: _titleController.text.trim(),

description:
_descriptionController.text.trim(),

  imageUrls: imageUrls,

location:
_locationController.text.trim(),

city: user.city,

category: _selectedCategory!,

reporterId:
FirebaseAuth.instance.currentUser!.uid,

reporterName: user.fullName,

  status: requireApproval
      ? NewsStatus.pending
      : NewsStatus.approved,

likes: 0,

views: 0,

createdAt: DateTime.now(),
);
if (_isEditMode) {
  await NewsService.instance.updateNews(
    newsId: widget.editNewsId!,
    title: _titleController.text.trim(),
    description: _descriptionController.text.trim(),
    location: _locationController.text.trim(),
    category: _selectedCategory!,
  );
} else {
  await NewsService.instance.createNews(news);
}

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"News submitted successfully.",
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
}
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("Post News"),
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [

// ================= Images =================

const Text(
"News Images",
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
border: Border.all(
color: Colors.grey,
),
),
child: const Column(
mainAxisAlignment:
MainAxisAlignment.center,
children: [
Icon(
Icons.add_a_photo,
size: 32,
),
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
margin: const EdgeInsets.only(
right: 12,
),
child: ClipRRect(
borderRadius:
BorderRadius.circular(16),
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
onTap: () =>
_removeImage(index),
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

// ================= Title =================

const Text(
"News Title",
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 8),

TextFormField(
controller: _titleController,
decoration: InputDecoration(
hintText: "Enter a short title",
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(16),
borderSide: BorderSide.none,
),
),
  validator: (value) {
    final title = value?.trim() ?? '';

    if (!_requireTitle && title.isEmpty) {
      return null;
    }

    if (_requireTitle && title.isEmpty) {
      return "Please enter a title";
    }

    return null;
  },
),

const SizedBox(height: 20),

// ================= Description =================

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
hintText:
"Describe what happened...",
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(16),
borderSide: BorderSide.none,
),
),
  validator: (value) {
    final description = value?.trim() ?? '';

    if (!_requireDescription && description.isEmpty) {
      return null;
    }

    if (_requireDescription && description.isEmpty) {
      return "Please enter description";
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
borderRadius:
BorderRadius.circular(16),
borderSide: BorderSide.none,
),
),
items: _categories
.map(
(category) =>
DropdownMenuItem(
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

const SizedBox(height: 20),
  // ================= Location =================

  const Text(
    "Location",
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),

  const SizedBox(height: 8),

  TextFormField(
    controller: _locationController,
    decoration: InputDecoration(
      hintText: "Enter location",
      prefixIcon: const Icon(Icons.location_on),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    validator: (value) {
      final location = value?.trim() ?? '';

      if (!_requireLocation && location.isEmpty) {
        return null;
      }

      if (_requireLocation && location.isEmpty) {
        return "Please enter the location";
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

  // ================= Submit =================

  SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
      onPressed: submitNews,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: const Text(
        "Post News",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  ),

  const SizedBox(height: 30),
],
),
),
),
);
}
}