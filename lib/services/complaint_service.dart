import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firestore_service.dart';
import '../models/complaint.dart';

class ComplaintService extends ChangeNotifier {
  static const _storageKey = 'city_pulse_complaints';

  final List<Complaint> _complaints = [];
  final FirestoreService _firestoreService = FirestoreService();
  List<Complaint> get complaints => List.unmodifiable(_complaints);

  int get count => _complaints.length;

  Future<void> load() async {
    _complaints.clear();

    try {
      final firebaseComplaints =
      await _firestoreService.getComplaints();

      _complaints.addAll(firebaseComplaints);
    } catch (e) {
      debugPrint("Firestore load failed: $e");

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);

      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;

        for (final item in list) {
          _complaints.add(
            Complaint.fromJson(item as Map<String, dynamic>),
          );
        }
      }
    }

    notifyListeners();
  }

  Future<void> add(Complaint complaint, {File? imageFile}) async {
    String? imagePath;
    if (imageFile != null) {
      imagePath = await _persistImage(complaint.id, imageFile);
    }

    final toSave = Complaint(
      id: complaint.id,
      category: complaint.category,
      title: complaint.title,
      description: complaint.description,
      location: complaint.location,
      status: complaint.status,
      date: complaint.date,
      imagePath: imagePath ?? complaint.imagePath,
    );

    _complaints.insert(0, toSave);

// Save to Firestore
    await _firestoreService.addComplaint(toSave);

// Save locally (offline backup)
    await _save();

    notifyListeners();
  }

  Future<void> remove(String id) async {
    final complaint = findById(id);
    if (complaint?.imagePath != null) {
      final file = File(complaint!.imagePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    _complaints.removeWhere((c) => c.id == id);

// Delete from Firestore
    await _firestoreService.deleteComplaint(id);

// Delete locally
    await _save();

    notifyListeners();
  }

  Complaint? findById(String id) {
    for (final complaint in _complaints) {
      if (complaint.id == id) {
        return complaint;
      }
    }
    return null;
  }

  static String generateId() {
    return 'CP${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<String?> _persistImage(String complaintId, File source) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory(p.join(dir.path, 'complaints'));
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final ext = p.extension(source.path);
      final safeExt = ext.isEmpty ? '.jpg' : ext;
      final destPath = p.join(folder.path, '$complaintId$safeExt');
      await source.copy(destPath);
      return destPath;
    } catch (e) {
      debugPrint('Failed to save complaint image: $e');
      return source.path;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _complaints.map((c) => c.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }
}
