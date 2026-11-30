import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Provides image-selection utilities for the receipt upload experience.
class ImageService {
  ImageService();

  /// Opens the gallery and returns a selected image if the user chooses one.
  Future<XFile?> pickFromGallery() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    // TODO: Replace this with storage upload and backend metadata persistence.
    return image;
  }

  /// Converts an image file into byte data for preview and in-memory rendering.
  Future<Uint8List?> readImageBytes(XFile file) async {
    return file.readAsBytes();
  }
}
