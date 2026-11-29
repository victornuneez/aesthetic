import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:web/web.dart' as web;

Future<XFile?> captureWebPhoto(BuildContext context) {
  return Navigator.of(context).push<XFile>(
    MaterialPageRoute(builder: (_) => const _WebCameraScreen()),
  );
}

class _WebCameraScreen extends StatefulWidget {
  const _WebCameraScreen();

  @override
  State<_WebCameraScreen> createState() => _WebCameraScreenState();
}

class _WebCameraScreenState extends State<_WebCameraScreen> {
  web.HTMLVideoElement? _video;
  web.MediaStream? _stream;
  bool _ready = false;
  String? _error;

  void _stopTracks(web.MediaStream stream) {
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }

  void _stopCamera() {
    final stream = _stream;
    if (stream != null) _stopTracks(stream);
    _stream = null;
    _video?.srcObject = null;
  }

  Future<void> _startCamera(web.HTMLVideoElement video) async {
    _video = video;
    video
      ..autoplay = true
      ..muted = true
      ..setAttribute('playsinline', '')
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'contain'
      ..style.backgroundColor = '#151719';
    try {
      if (!web.window.isSecureContext) {
        throw StateError('La cámara requiere HTTPS.');
      }
      final stream = await web.window.navigator.mediaDevices.getUserMedia(
        web.MediaStreamConstraints(video: true.toJS, audio: false.toJS),
      ).toDart;
      // Si se cerró la pantalla durante la solicitud de permiso, apagar la cámara.
      if (!mounted) {
        _stopTracks(stream);
        return;
      }
      _stream = stream;
      video.srcObject = stream;
      await video.play().toDart.timeout(const Duration(seconds: 15));
      for (var i = 0; i < 100 && mounted && video.readyState < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (!mounted) return;
      if (video.readyState < 2 || video.videoWidth == 0 || video.videoHeight == 0) {
        throw StateError('No hay una imagen disponible de la cámara.');
      }
      setState(() => _ready = true);
    } catch (_) {
      _stopCamera();
      if (mounted) {
        setState(() {
          _ready = false;
          _error = 'No se pudo abrir la cámara. Revisá el permiso del navegador y que haya una cámara disponible. También podés importar una imagen.';
        });
      }
    }
  }

  void _capture() {
    final video = _video;
    if (!_ready || video == null || video.videoWidth == 0 || video.videoHeight == 0) return;
    try {
      final canvas = web.HTMLCanvasElement()
        ..width = video.videoWidth
        ..height = video.videoHeight;
      final context2d = canvas.getContext('2d') as web.CanvasRenderingContext2D;
      context2d.drawImage(video, 0, 0);
      final dataUrl = canvas.toDataURL('image/png');
      final bytes = base64Decode(dataUrl.substring(dataUrl.indexOf(',') + 1));
      final picture = XFile.fromData(bytes, name: 'aesthetic-camera.png', mimeType: 'image/png');
      _stopCamera();
      Navigator.of(context).pop(picture);
    } catch (_) {
      setState(() => _error = 'No se pudo capturar la foto. Intentá nuevamente.');
    }
  }

  @override
  void dispose() {
    _stopCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f2),
      appBar: AppBar(title: const Text('Tomar foto'), backgroundColor: Colors.white),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Permití el acceso a tu cámara para ver la imagen en directo. No se graba audio.'),
                const SizedBox(height: 16),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: HtmlElementView.fromTagName(
                      tagName: 'video',
                      onElementCreated: (element) {
                        if (mounted) _startCamera(element as web.HTMLVideoElement);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!, textAlign: TextAlign.center),
                  )
                else if (!_ready)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('Esperando acceso a la cámara…'),
                  ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton.icon(
                      onPressed: _ready ? _capture : null,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Capturar foto'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
