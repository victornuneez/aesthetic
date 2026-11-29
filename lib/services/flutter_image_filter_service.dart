import 'package:flutter_image_filters/flutter_image_filters.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;

class FiltersService {
  // Metodo que crea y devuelve on objeto textureSource que representa la imagen en una estrucutura de pixeles.
  Future<
    TextureSource
  >
  loadImage(
    Uint8List bytes,
  ) async {
    return await TextureSource.fromMemory(
      bytes,
    );
  }

  Future<
    ui.Image
  >
  original(
    TextureSource source,
  ) async {
    final configuration = BrightnessShaderConfiguration();

    configuration.brightness = 0.0;

    return await configuration.export(
      source,
      source.size,
    );
  }

  Future<
    ui.Image
  >
  blackAndWhite(
    TextureSource source,
  ) async {
    final configuration = GrayscaleShaderConfiguration();

    return await configuration.export(
      source,
      source.size,
    );
  }

  Future<
    ui.Image
  >
  monochrome(
    TextureSource source,
  ) async {
    final configuration = MonochromeShaderConfiguration();

    return await configuration.export(
      source,
      source.size,
    );
  }

  Future<
    ui.Image
  >
  duotone(
    TextureSource source,
  ) async {
    final configuration = FalseColorShaderConfiguration();

    return await configuration.export(
      source,
      source.size,
    );
  }

  Future<
    ui.Image
  >
  poster(
    TextureSource source,
  ) async {
    final configuration = PosterizeShaderConfiguration();
    configuration.colorLevels = 3.0;

    return await configuration.export(
      source,
      source.size,
    );
  }
}
