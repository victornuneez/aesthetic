import 'package:flutter/material.dart';

class WebHomeView extends StatelessWidget {
  const WebHomeView({super.key, required this.busy, required this.onImport, required this.onCamera});
  final bool busy;
  final VoidCallback onImport, onCamera;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f2),
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('aesthetic', style: TextStyle(fontWeight: FontWeight.w700))),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xffdedfda))),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.photo_camera_back_outlined, size: 56, color: Color(0xff345744)),
                    const SizedBox(height: 24),
                    Text('Tu foto, tu estilo.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text('Importá una imagen o tomá una foto. Probá los cinco filtros y descargá tu resultado.', textAlign: TextAlign.center),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 12, runSpacing: 12, alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xff345744), minimumSize: const Size(180, 48)), onPressed: busy ? null : onImport, icon: const Icon(Icons.upload_file), label: const Text('Importar imagen')),
                        OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size(180, 48)), onPressed: busy ? null : onCamera, icon: const Icon(Icons.camera_alt_outlined), label: const Text('Tomar foto')),
                      ],
                    ),
                    if (busy) const Padding(padding: EdgeInsets.only(top: 20), child: LinearProgressIndicator()),
                    const SizedBox(height: 28),
                    const Text('Edición local · Sin subir tus fotos a un servidor', textAlign: TextAlign.center, style: TextStyle(color: Color(0xff5e645e), fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
