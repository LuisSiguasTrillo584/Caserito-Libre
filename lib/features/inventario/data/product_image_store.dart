import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Origen de la foto.
enum PhotoSource { camera, gallery }

/// Resultado de elegir una foto.
sealed class PhotoResult {
  const PhotoResult();
}

class PhotoSaved extends PhotoResult {
  const PhotoSaved(this.path);
  final String path;
}

class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

class PhotoRejected extends PhotoResult {
  const PhotoRejected(this.reason);
  final String reason;
}

/// Guarda las fotos de productos en la carpeta privada de la app.
///
/// Seguridad: solo imágenes (jpg, png, webp, heic), máximo 10 MB, y se
/// reducen a 900 px y calidad 82 % (también ahorra espacio). Nunca se
/// suben a internet ni se guardan en la galería pública.
class ProductImageStore {
  ProductImageStore({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const maxBytes = 10 * 1024 * 1024;
  static const allowedExtensions = {'jpg', 'jpeg', 'png', 'webp', 'heic'};

  /// La cámara solo existe en el celular; en Windows se elige un archivo.
  static bool get cameraAvailable =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<PhotoResult> pick(PhotoSource source, String productId) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 82,
      );
    } catch (_) {
      return const PhotoRejected(
        'No se pudo abrir la cámara o la galería. Revisa los permisos.',
      );
    }
    if (file == null) return const PhotoCancelled();

    final ext = file.name.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      return const PhotoRejected('Elige una foto (JPG, PNG o WEBP).');
    }
    final bytes = await file.length();
    if (bytes > maxBytes) {
      return const PhotoRejected('La foto pesa más de 10 MB. Elige otra.');
    }

    final dir = await getApplicationSupportDirectory();
    final folder = Directory('${dir.path}${Platform.pathSeparator}productos');
    await folder.create(recursive: true);
    // Nombre propio (no el original del archivo) para evitar rutas raras.
    final safeId = productId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = '${folder.path}${Platform.pathSeparator}$safeId-$stamp.$ext';
    await File(file.path).copy(target);
    return PhotoSaved(target);
  }

  /// Borra una foto que ya no se usa.
  Future<void> delete(String? path) async {
    if (path == null) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
