import 'dart:typed_data';
import 'save_image_native.dart'
    if (dart.library.js_interop) 'save_image_web.dart' as platform;

class GalServices {
  Future<void> saveImageToGallery(Uint8List bytes) async {
    await platform.saveImage(bytes);
  }
}
