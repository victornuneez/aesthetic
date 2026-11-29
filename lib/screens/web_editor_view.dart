import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class WebEditorView extends StatelessWidget {
  const WebEditorView({super.key, required this.image, required this.busy, required this.selected, required this.onFilter, required this.onSave, required this.filename});
  final ui.Image? image;
  final bool busy;
  final int selected;
  final List<VoidCallback> onFilter;
  final VoidCallback onSave;
  final String filename;

  static const names = ['Original', 'Blanco y negro', 'Sepia', 'Duotono', 'Poster'];
  static const icons = [Icons.image_outlined, Icons.tonality, Icons.filter_vintage_outlined, Icons.contrast, Icons.palette_outlined];

  @override
  Widget build(BuildContext context) {
    final enabled = !busy && image != null;
    Widget preview() => Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: const Color(0xffe6e8e3), borderRadius: BorderRadius.circular(16)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image != null)
            Padding(padding: const EdgeInsets.all(12), child: RawImage(image: image, fit: BoxFit.contain))
          else if (!busy)
            const Center(child: Text('No se pudo cargar la imagen')),
          if (busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
    Widget controls(bool wide) => Card(
      color: Colors.white, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xffdedfda))),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Filtros', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(filename, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xff5e645e))),
            if (image != null) Text('${image!.width} × ${image!.height} px'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: List.generate(names.length, (index) => ChoiceChip(
                avatar: Icon(icons[index], size: 18),
                label: Text(names[index]),
                selected: selected == index,
                selectedColor: const Color(0xffd8e8db),
                onSelected: enabled ? (_) => onFilter[index]() : null,
              )),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xff345744), minimumSize: const Size(0, 48)),
              onPressed: enabled ? onSave : null,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Descargar PNG'),
            ),
            const SizedBox(height: 10),
            const Text('Cada filtro se aplica a la foto original.', style: TextStyle(fontSize: 12, color: Color(0xff5e645e))),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f2),
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('aesthetic / Editor')),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth >= 850 && constraints.maxHeight >= 450) {
            return Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1440),
              child: Padding(padding: const EdgeInsets.all(24), child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: SizedBox(height: constraints.maxHeight - 48, child: preview())),
                  const SizedBox(width: 20),
                  SizedBox(width: 300, child: SingleChildScrollView(child: controls(true))),
                ],
              )),
            ));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              SizedBox(height: (constraints.maxHeight * .50).clamp(220.0, 480.0).toDouble(), width: double.infinity, child: preview()),
              const SizedBox(height: 12),
              controls(false),
            ]),
          );
        }),
      ),
    );
  }
}
