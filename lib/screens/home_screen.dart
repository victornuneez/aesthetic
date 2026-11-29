import 'package:aesthetic/screens/filters_screen.dart';
import 'package:aesthetic/services/image_picker_service.dart';
import 'package:aesthetic/services/permission_handler_service.dart';
import 'package:aesthetic/widgets/permission_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'web_camera_stub.dart' if (dart.library.js_interop) 'web_camera_screen.dart';
import 'web_home_view.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen
    extends
        StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<
    HomeScreen
  >
  createState() => _HomeScreenState();
}

class _HomeScreenState
    extends
        State<
          HomeScreen
        > {
  // SERVICIOS
  final imagePickerService = ImagePickerService();
  final permissionService = PermissionHandlerService();

  bool _picking = false;

  Future<void> _pickImage(bool camera) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      if (camera && !kIsWeb) {
        var status = await permissionService.checkCameraPermission();
        if (status.isDenied) status = await permissionService.requestCameraPermission();
        if (!mounted) return;
        if (status.isPermanentlyDenied) {
          await _showPermissionDialog();
          return;
        }
        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permiso de cámara no concedido')),
          );
          return;
        }
      }
      final picture = camera
          ? (kIsWeb ? await captureWebPhoto(context) : await imagePickerService.loadImageFromCamera())
          : await imagePickerService.loadImageFromGallery();
      if (!mounted || picture == null) return;
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => FiltersScreen(image: picture),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la imagen')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  // Metodo auxiliar que crea el alertDialog para abrir las configuraciones de la app.
  Future<
    void
  >
  _showPermissionDialog() async {
    await showDialog(
      context: context,
      builder:
          (
            context,
          ) {
            return PermissionDialog(
              permissionService: permissionService,
            );
          },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (kIsWeb) return WebHomeView(busy: _picking, onImport: () => _pickImage(false), onCamera: () => _pickImage(true));
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Icon(
          Icons.home_outlined,
          size: 40,
          color: Colors.white,
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '¡Bienvenido a aesthetic!',
              style: TextStyle(
                fontSize: 25,
                color: Colors.black,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 2,
            ),
            Text(
              'Agrega tus fotos con el boton de abajo',
              style: TextStyle(
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
      // BOTON DE AGREGAR FOTOS
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        child: Icon(
          Icons.add,
        ),
        onPressed: _picking ? null : () {
          showDialog(
            context: context,
            builder:
                (
                  context,
                ) {
                  // DIALOG DE SELECCION
                  return AlertDialog(
                    backgroundColor: Colors.black,
                    actionsAlignment: MainAxisAlignment.spaceAround,
                    actions: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // OPCION DE TOMAR FOTO (solo en dispositivos nativos)
                          if (!kIsWeb) TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _pickImage(true);
                            },
                            child: Text(
                              'Tomar foto',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // OPCION DE ELEGIR DE LA GALERIA
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _pickImage(false);
                            },
                            child: Text(
                              kIsWeb ? 'Elegir imagen' : 'Importar desde la galeria',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
          );
        },
      ),
    );
  }
}
