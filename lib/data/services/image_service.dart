import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Manages the application image store.
///
/// All product/logo images are copied into
/// `Application Documents/Quotation Generator/images/` with unique names so
/// the app never references temporary or user-removable paths.
class ImageService {
  static const _uuid = Uuid();

  Directory? _imagesDir;

  Future<Directory> imagesDirectory() async {
    if (_imagesDir != null) return _imagesDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'Quotation Generator', 'images'));
    if (!await dir.exists()) await dir.create(recursive: true);
    _imagesDir = dir;
    return dir;
  }

  /// Copies [sourcePath] into the image store and returns the stored path.
  /// Renames the file with a UUID to prevent duplicate names.
  Future<String> importImage(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw Exception('Image not found: $sourcePath');
    }
    final dir = await imagesDirectory();
    final ext = p.extension(sourcePath).toLowerCase();
    final name = '${_uuid.v4()}$ext';
    final target = p.join(dir.path, name);
    await source.copy(target);
    return target;
  }

  /// Writes raw bytes into the store (used by the seed importer).
  Future<String> importBytes(List<int> bytes, String extension) async {
    final dir = await imagesDirectory();
    final ext = extension.startsWith('.') ? extension : '.$extension';
    final target = p.join(dir.path, '${_uuid.v4()}$ext');
    await File(target).writeAsBytes(bytes);
    return target;
  }

  /// Duplicates an already-stored image (used when duplicating products).
  Future<String?> copyImage(String storedPath) async {
    final source = File(storedPath);
    if (!await source.exists()) return null;
    final dir = await imagesDirectory();
    final ext = p.extension(storedPath);
    final target = p.join(dir.path, '${_uuid.v4()}$ext');
    await source.copy(target);
    return target;
  }

  Future<void> deleteImage(String storedPath) async {
    try {
      final file = File(storedPath);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Non-fatal: orphaned files are cleaned up on next backup.
    }
  }
}
