import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<void> saveImage(Uint8List bytes) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'image/png'));
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = 'aesthetic-${DateTime.now().millisecondsSinceEpoch}.png';
  web.document.body?.append(anchor);
  try {
    anchor.click();
  } finally {
    anchor.remove();
    // Give the browser time to start consuming the object URL.
    await Future<void>.delayed(const Duration(seconds: 1));
    web.URL.revokeObjectURL(url);
  }
}
