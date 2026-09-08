import 'package:aesthetic/screens/filters_screen.dart';
import 'package:aesthetic/services/image_picker_service.dart';
import 'package:aesthetic/services/permission_handler_service.dart';
import 'package:aesthetic/widgets/permission_dialog.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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

  @override
  void initState() {
    super.initState();

    // Pedimos el acceso a la camara al construir la interfaz de la app por primera vez.
    _initRequestCameraPermission();
  }

  // Metodo que intermediario que solicita al servicio el permiso de la camara del dispositivo
  Future<
    void
  >
  _initRequestCameraPermission() async {
    final status = await permissionService.requestCameraPermission();
    debugPrint(
      'Estado de permisos actual: $status',
    );

    if (status.isPermanentlyDenied) {
      await _showPermissionDialog();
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

  // Metodo auxiliar que crea y navega a la pantalla de filtros.
  void _navigateFiltersScreen(
    XFile picture,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (
              context,
            ) {
              return FiltersScreen(
                image: picture,
              );
            },
      ),
    );
  }

  // Metodo intermediario que obtiene la imagen desde la camara del dispositivo.
  Future<
    void
  >
  _getImageFromCamera() async {
    final status = await permissionService.checkCameraPermission();
    debugPrint(
      'Estado actual: $status',
    );

    // ESTADO CONCEDIDO
    if (status.isGranted) {
      final picture = await imagePickerService.loadImageFromCamera();

      if (picture ==
          null) {
        return;
      }

      _navigateFiltersScreen(
        picture,
      );

      // ESTADO DENEGADO
    } else if (status.isDenied) {
      final newStatus = await permissionService.requestCameraPermission();

      if (newStatus.isGranted) {
        final picture = await imagePickerService.loadImageFromCamera();

        if (picture ==
            null) {
          return;
        }

        _navigateFiltersScreen(
          picture,
        );
      }

      // ESTADO PERMANENTEMENTE DENEGADO.
    } else if (status.isPermanentlyDenied) {
      _showPermissionDialog();
    }
  }

  // Metodo intermediario que obtiene la imagen desde la galeria del dispositivo.
  Future<
    void
  >
  _getImageFromGallery() async {
    final picture = await imagePickerService.loadImageFromGallery();

    if (picture ==
        null) {
      return;
    }

    _navigateFiltersScreen(
      picture,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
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
        onPressed: () {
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
                          // OPCION DE TOMAR FOTO
                          TextButton(
                            onPressed: _getImageFromCamera,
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
                            onPressed: _getImageFromGallery,
                            child: Text(
                              'Importar desde la galeria',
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
