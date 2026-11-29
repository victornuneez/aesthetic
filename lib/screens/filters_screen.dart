import 'dart:ui' as ui;
import 'web_editor_view.dart';
import 'package:aesthetic/services/flutter_image_filter_service.dart';
import 'package:aesthetic/services/gal_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_filters/flutter_image_filters.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FiltersScreen
    extends
        StatefulWidget {
  // Propiedad que recibe la imagen obtenida en el Home.
  final XFile image;

  const FiltersScreen({
    super.key,
    required this.image,
  });

  @override
  State<
    FiltersScreen
  >
  createState() => _FiltersScreenState();
}

class _FiltersScreenState
    extends
        State<
          FiltersScreen
        > {
  // SERVICIOS
  final filterServices = FiltersService();
  final galServices = GalServices();

  // ESTADOS
  TextureSource? textureSource;
  ui.Image? filteredImage;

  @override
  void initState() {
    super.initState();

    _loadTexture();
  }

  bool _busy = true;
  int _selectedFilter = 0;

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // Carga la textura y evita actualizar una pantalla que ya fue cerrada.
  Future<void> _loadTexture() async {
    try {
      final texture = await filterServices.loadImage(await widget.image.readAsBytes());
      if (!mounted) {
        texture.image.dispose();
        return;
      }
      setState(() => textureSource = texture);
    } catch (error) {
      _showError('No se pudo cargar la imagen.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Una sola operación a la vez evita que un resultado anterior reemplace otro.
  Future<void> _applyFilter(Future<ui.Image> Function(TextureSource) filter, int index) async {
    final source = textureSource;
    if (_busy || source == null) return;
    setState(() => _busy = true);
    try {
      final filtered = await filter(source);
      if (!mounted) {
        filtered.dispose();
        return;
      }
      final previous = filteredImage;
      setState(() { filteredImage = filtered; _selectedFilter = index; });
      previous?.dispose();
    } catch (error) {
      _showError('No se pudo aplicar el filtro.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> applyBrightnessFilter() => _applyFilter(filterServices.original, 0);
  Future<void> applyBlackAndWhite() => _applyFilter(filterServices.blackAndWhite, 1);
  Future<void> applyMonochrome() => _applyFilter(filterServices.monochrome, 2);
  Future<void> applyDuotone() => _applyFilter(filterServices.duotone, 3);
  Future<void> applyPoster() => _applyFilter(filterServices.poster, 4);

  // Exporta también la imagen original cuando todavía no se eligió un filtro.
  Future<void> saveImage() async {
    final source = textureSource;
    if (_busy || source == null) return;
    setState(() => _busy = true);
    ui.Image? snapshot;
    try {
      final image = filteredImage;
      if (image == null) {
        snapshot = await filterServices.original(source);
      } else {
        // El clon conserva los píxeles si la pantalla se cierra durante la exportación.
        snapshot = image.clone();
      }
      final byteData = await snapshot.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('No se pudo codificar la imagen');
      await galServices.saveImageToGallery(
        byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(kIsWeb ? 'Descarga PNG iniciada' : 'Imagen guardada')),
      );
    } catch (error) {
      _showError(kIsWeb ? 'No se pudo descargar la imagen.' : 'No se pudo guardar la imagen. Revisá los permisos de galería.');
    } finally {
      snapshot?.dispose();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    filteredImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (kIsWeb) return WebEditorView(image: filteredImage ?? textureSource?.image, busy: _busy, selected: _selectedFilter, onFilter: [applyBrightnessFilter, applyBlackAndWhite, applyMonochrome, applyDuotone, applyPoster], onSave: saveImage, filename: widget.image.name);
    return Scaffold(
      backgroundColor: Colors.grey,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.black,
        title: Text(
          'Filtros',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        actions: [
          IconButton(
            iconSize: 32,
            color: Colors.white,
            onPressed: _busy || textureSource == null ? null : saveImage,
            icon: Icon(
              Icons.save_alt_sharp,
            ),
          ),
        ],
      ),
      body: _busy && textureSource == null ? const Center(child: CircularProgressIndicator()) : Center(
        child:
            textureSource == null
            ? const Text('No se pudo cargar la imagen')
            : RawImage(image: filteredImage ?? textureSource!.image, fit: BoxFit.contain),
      ),
      bottomNavigationBar: Container(
        height: 85,
        color: Colors.black,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
            horizontal: 16,
          ),
          children: [
            Center(
              child: ElevatedButton(
                onPressed: _busy || textureSource == null ? null : applyBrightnessFilter,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black,
                  fixedSize: Size(
                    20,
                    45,
                  ),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(
                      10,
                    ),
                  ),
                ),
                child: Text(
                  'ORIGINAL',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 12,
            ),
            Center(
              child: ElevatedButton(
                onPressed: _busy || textureSource == null ? null : applyBlackAndWhite,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.grey,
                  fixedSize: Size(
                    20,
                    45,
                  ),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(
                      10,
                    ),
                  ),
                ),
                child: Text(
                  'B&W',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 12,
            ),
            Center(
              child: ElevatedButton(
                onPressed: _busy || textureSource == null ? null : applyMonochrome,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  fixedSize: Size(
                    20,
                    45,
                  ),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(
                      10,
                    ),
                  ),
                ),
                child: Text(
                  'SEPIA',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 12,
            ),
            Center(
              child: ElevatedButton(
                onPressed: _busy || textureSource == null ? null : applyDuotone,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.indigoAccent,
                  fixedSize: Size(
                    20,
                    45,
                  ),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(
                      10,
                    ),
                  ),
                ),
                child: Text(
                  'DUOTONE',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 12,
            ),
            Center(
              child: ElevatedButton(
                onPressed: _busy || textureSource == null ? null : applyPoster,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  fixedSize: Size(
                    20,
                    45,
                  ),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(
                      10,
                    ),
                  ),
                ),
                child: Text(
                  'POSTER',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 12,
            ),
          ],
        ),
      ),
    );
  }
}
