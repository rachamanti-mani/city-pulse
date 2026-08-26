import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class EventImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<List<String>> uploadImages(List<File> images) async {
    List<String> imageUrls = [];

    for (final image in images) {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';

      final ref = _storage.ref().child('event_images/$fileName');

      await ref.putFile(image);

      final downloadUrl = await ref.getDownloadURL();

      imageUrls.add(downloadUrl);
    }

    return imageUrls;
  }
}