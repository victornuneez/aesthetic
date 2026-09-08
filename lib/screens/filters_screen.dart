import 'dart:ui' as ui;
import 'package:aesthetic/services/flutter_image_filter_service.dart';
import 'package:aesthetic/services/gal_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_filters/flutter_image_filters.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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

  // Metodo que convierte la imagen recibida en un objeto TextureSource listo para utilizar
  Future<
    void
  >
  _loadTexture() async {
    final file = File(
      widget.image.path,
    );
    final texture = await filterServices.loadImage(
      file,
    );

    setState(
      () {
        textureSource = texture;
      },
    );
  }

  Future<
    void
  >
  applyBrightnessFilter() async {
    if (textureSource ==
        null) {
      return;
    }

    final filtered = await filterServices.original(
      textureSource!,
    );

    setState(
      () {
        filteredImage = filtered;
      },
    );
  }

  Future<
    void
  >
  applyBlackAndWhite() async {
    if (textureSource ==
        null) {
      return;
    }

    final filtered = await filterServices.blackAndWhite(
      textureSource!,
    );

    setState(
      () {
        filteredImage = filtered;
      },
    );
  }

  Future<
    void
  >
  applyMonochrome() async {
    if (textureSource ==
        null) {
      return;
    }

    final filtered = await filterServices.monochrome(
      textureSource!,
    );

    setState(
      () {
        filteredImage = filtered;
      },
    );
  }

  Future<
    void
  >
  applyDuotone() async {
    if (textureSource ==
        null) {
      return;
    }

    final filtered = await filterServices.duotone(
      textureSource!,
    );

    setState(
      () {
        filteredImage = filtered;
      },
    );
  }

  Future<
    void
  >
  applyPoster() async {
    if (textureSource ==
        null) {
      return;
    }

    final filtered = await filterServices.poster(
      textureSource!,
    );

    setState(
      () {
        filteredImage = filtered;
      },
    );
  }

  // Metodo para guardar la imagen con filtros en la galeria del dispositivo.
  Future<
    void
  >
  saveImage() async {
    final byteData = await filteredImage!.toByteData(
      format: ui.ImageByteFormat.png,
    );

    final imageSave = byteData!.buffer.asUint8List();

    await galServices.saveImageToGallery(
      imageSave,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          'Imagen guardada',
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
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
            onPressed: saveImage,
            icon: Icon(
              Icons.save_alt_sharp,
            ),
          ),
        ],
      ),
      body: Center(
        child:
            filteredImage ==
                null
            ? Image.file(
                File(
                  widget.image.path,
                ),
              )
            : RawImage(
                image: filteredImage,
              ),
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
                onPressed: applyBrightnessFilter,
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
                onPressed: applyBlackAndWhite,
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
                onPressed: applyMonochrome,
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
                onPressed: applyDuotone,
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
                onPressed: applyPoster,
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
