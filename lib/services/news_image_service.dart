import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class NewsImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<List<String>> uploadImages(List<File> images) async {
    final List<String> imageUrls = [];

    for (final image in images) {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';

      final ref = _storage.ref().child('news_images/$fileName');

      await ref.putFile(image);

      final downloadUrl = await ref.getDownloadURL();

      imageUrls.add(downloadUrl);
    }

    return imageUrls;
  }
}