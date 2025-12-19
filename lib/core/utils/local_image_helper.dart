import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalImageHelper {
  LocalImageHelper._();

  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImageFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(directory.path, 'product_images'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final fileName =
        'prd_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
    final newPath = p.join(folder.path, fileName);
    final newFile = await File(picked.path).copy(newPath);
    return newFile.path;
  }
}


