import 'dart:typed_data';
import 'package:gal/gal.dart';

Future<void> saveImage(Uint8List bytes) async {
  await Gal.putImageBytes(bytes, album: 'aesthetic');
}
