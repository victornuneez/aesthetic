# Aesthetic

Aplicación móvil desarrollada en **Flutter** que permite capturar o importar una foto, aplicarle filtros y previsualizar el resultado y guardar el resultado en la galería del dispositivo.

## Live Demo

[Probar Aesthetic en el navegador](https://victornuneez.github.io/aesthetic/).

La versión web permite importar una imagen local o capturar una foto desde la cámara del navegador (HTTPS y permiso explícito), aplicar los cinco filtros y descargar el PNG. La interfaz se adapta a escritorio y pantallas pequeñas. No utiliza el álbum nativo; el procesamiento ocurre en el navegador. No se envían fotos a un servidor. La cámara se apaga al capturar o cerrar la pantalla.

## Flujo de la app

1. **Seleccionar**: el usuario elige entre tomar una foto con la cámara o importarla desde la galería.
2. **Editar**: la imagen se muestra en una pantalla de edición con una barra de filtros en la parte inferior; cada filtro se aplica de forma asíncrona y su resultado se muestra al finalizar.
3. **Guardar**: la imagen original o filtrada se exporta y se guarda en la galería del dispositivo, mostrando una confirmación al usuario.

## Arquitectura del proyecto

```mermaid
flowchart TD
    H[HomeScreen] --> P[Permisos e ImagePickerService]
    P --> F[FiltersScreen]
    F --> S[FiltersService]
    S --> I[Imagen procesada]
    I --> G[GalServices]
    G --> A[Galería: álbum aesthetic]
```


El proyecto sigue una separación entre **screens** (UI/estado), **widgets** (componentes reutilizables) y **services** (lógica de acceso a plugins nativos), aislando cada dependencia de terceros detrás de una clase de servicio propia.

```
lib/
├── main.dart                          # Punto de entrada, configura MaterialApp
├── screens/
│   ├── home_screen.dart               # Pantalla principal: selección de imagen y permisos
│   └── filters_screen.dart            # Pantalla de edición: filtros y guardado
├── widgets/
│   └── permission_dialog.dart         # Diálogo para redirigir a Configuración si el permiso fue denegado permanentemente
└── services/
    ├── image_picker_service.dart      # Wrapper de `image_picker`
    ├── permission_handler_service.dart# Wrapper de `permission_handler`
    ├── flutter_image_filter_service.dart # Wrapper de `flutter_image_filters`
    └── gal_services.dart              # Wrapper de `gal` para guardar en galería
```

## Dependencias (plugins) utilizadas

| Categoría | Plugin | Uso en el proyecto |
|---|---|---|
| Captura de imágenes | `image_picker` | Obtener foto desde cámara o galería (`ImagePickerService`) |
| Filtros | `flutter_image_filters` | Aplicar shaders (brillo, escala de grises, monocromo, false color, posterizado) sobre un `TextureSource` (`FiltersService`) |
| Guardado | `gal` | Guardar los bytes PNG de la imagen editada en la galería (`GalServices`) |
| Permisos | `permission_handler` | Solicitar, consultar y redirigir a configuración el permiso de cámara (`PermissionHandlerService`) |

## Detalle por módulo

### `main.dart`
Inicializa la app con `runApp`, define `MyApp` como `StatelessWidget` raíz con un `MaterialApp` sin banner de debug, cuya pantalla inicial es `HomeScreen`.

### `HomeScreen`
- Solicita el permiso de cámara únicamente al elegir tomar una foto.
- Botón flotante (`FloatingActionButton`) que abre un `AlertDialog` con dos opciones:
  - **Tomar foto**: llama a `_pickImage(true)`, que revisa el estado del permiso:
    - `isGranted` → abre la cámara directamente.
    - `isDenied` → vuelve a solicitar el permiso; si se concede, abre la cámara.
    - `isPermanentlyDenied` → muestra el diálogo para ir a Configuración.
  - **Importar desde la galería**: llama a `_pickImage(false)`, que no requiere permiso explícito porque `image_picker` gestiona el acceso a la galería internamente.
- Si el usuario cancela la selección (`XFile` nulo), no ocurre ninguna navegación. Se cierra el diálogo antes de abrir el selector.
- Al obtener una imagen válida, navega a `FiltersScreen` pasándole el `XFile`.

### `PermissionDialog`
`StatelessWidget` que recibe el `PermissionHandlerService` por constructor. Muestra un `AlertDialog` con dos acciones:
- **Ir a configuraciones**: cierra el diálogo y llama a `openSettings()` (abre la pantalla de ajustes de la app en el sistema operativo).
- **Cancelar**: solo cierra el diálogo.

### `FiltersScreen`
- Recibe el `XFile` de la imagen seleccionada.
- En `initState`, convierte el archivo en un `TextureSource` (`_loadTexture`) mediante `FiltersService.loadImage`, necesario para aplicar los shaders.
- Durante la carga inicial del `TextureSource`, muestra un indicador de progreso. Una vez finalizada la carga, muestra la imagen original con `RawImage`; después de aplicar un filtro, utiliza `RawImage` con el `ui.Image` resultante. Si falla la carga, informa el error y mantiene los filtros y el guardado deshabilitados.
- Barra inferior horizontal (`ListView` con `scrollDirection: Axis.horizontal`) con 5 botones de filtro:

| Botón | Método | Filtro aplicado (`flutter_image_filters`) |
|---|---|---|
| ORIGINAL | `applyBrightnessFilter` | `BrightnessShaderConfiguration` con brillo `0.0` (imagen sin cambios) |
| B&W | `applyBlackAndWhite` | `GrayscaleShaderConfiguration` |
| SEPIA | `applyMonochrome` | `MonochromeShaderConfiguration` |
| DUOTONE | `applyDuotone` | `FalseColorShaderConfiguration` |
| POSTER | `applyPoster` | `PosterizeShaderConfiguration` con `colorLevels = 3.0` |

- **Guardar** (ícono en el `AppBar`): convierte el `ui.Image` filtrado a bytes PNG (`toByteData` + `ImageByteFormat.png`), los envía a `GalServices.saveImageToGallery`, y muestra un `SnackBar` de confirmación ("Imagen guardada"). También permite guardar la imagen original sin seleccionar un filtro. Los botones de filtros y guardado se deshabilitan mientras `_busy` es verdadero o no existe una textura válida. Las operaciones no se encolan: se impide iniciar otra hasta terminar la actual; se controlan excepciones y se verifica `mounted` antes de actualizar la interfaz.

### Servicios (`services/`)

- **`ImagePickerService`**: expone `loadImageFromGallery()` y `loadImageFromCamera()`, ambos usando `ImagePicker().pickImage(source: ...)`.
- **`PermissionHandlerService`**: expone `requestCameraPermission()`, `checkCameraPermission()` y `openSettings()`, encapsulando `Permission.camera` y `openAppSettings()`.
- **`FiltersService`**: expone `loadImage()` para crear el `TextureSource`, y un método por cada filtro (`original`, `blackAndWhite`, `monochrome`, `duotone`, `poster`), cada uno instanciando la configuración de shader correspondiente y exportándola sobre el tamaño original de la imagen.
- **`GalServices`**: expone `saveImageToGallery(Uint8List bytes)`, que usa `Gal.putImageBytes` en móvil y una descarga PNG en web.

## Manejo de permisos

El manejo de permisos se concentra en el flujo de captura por cámara (la galería no requiere permiso explícito vía `image_picker`):

1. El permiso se solicita al seleccionar la cámara, no al iniciar la app.
2. Cada vez que el usuario intenta tomar una foto, se vuelve a chequear el estado (`granted`, `denied`, `permanentlyDenied`) antes de abrir la cámara.
3. Si el permiso fue denegado permanentemente, se muestra un diálogo que redirige a la configuración del sistema en lugar de bloquear la app o lanzar una excepción.

### Configuración nativa

- Android: el manifiesto declara `CAMERA` y `WRITE_EXTERNAL_STORAGE` limitado hasta API 29.
- iOS: `Info.plist` declara `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` y `NSPhotoLibraryAddUsageDescription`.
- La selección mediante `image_picker` y la exportación mediante `gal` dependen de los permisos y del comportamiento del sistema operativo. Estas declaraciones no garantizan por sí solas que todos los flujos funcionen en todas las versiones; deben comprobarse en dispositivos reales.

## Requisitos para ejecutar el proyecto

El repositorio incluye el proyecto Flutter, sus dependencias y configuración nativa. Requiere Flutter con Dart compatible con ^3.12.2 y un dispositivo o emulador. Para iOS se necesita macOS y Xcode; la configuración de permisos y compilación debe comprobarse en el dispositivo.

```bash
git clone https://github.com/victornuneez/aesthetic.git
cd aesthetic
flutter doctor
flutter pub get
flutter run
```

## Verificación

```bash
flutter analyze
flutter test
```

La prueba de widgets comprueba la pantalla inicial y las opciones de selección. Para validar los plugins nativos, probar manualmente: cancelar el selector, denegar y conceder permisos, importar una imagen, guardar sin filtro, aplicar los cinco filtros, guardar en la galería y volver durante el procesamiento.

## Limitaciones

Proyecto académico de edición local. No incluye cuentas, sincronización ni edición avanzada. La compatibilidad de filtros y permisos debe verificarse en dispositivos Android/iOS; la versión web requiere comprobar cámara, filtros y descarga en un navegador compatible. Si no hay cámara o se deniega el permiso, se puede importar una imagen.

## Autor

Victor Nunez
