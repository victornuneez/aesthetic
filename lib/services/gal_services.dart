import 'dart:typed_data';

import 'package:gal/gal.dart';

class GalServices {
  // Metodo que guarda la imagen en la galeria.
  Future<
    void
  >
  saveImageToGallery(
    Uint8List bytes,
  ) async {
    await Gal.putImageBytes(
      bytes,
      album: 'aesthetic',
    );
  }
}
