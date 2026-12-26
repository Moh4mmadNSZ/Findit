import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Outcome of an image-picking attempt.
class ImagePickResult {
  const ImagePickResult({this.path, this.unavailable = false});

  /// Path of the photo copied into app-managed storage, if any.
  final String? path;

  /// True when the picker is not supported on this platform.
  final bool unavailable;

  /// True when a photo was selected and stored successfully.
  bool get success => path != null;

  /// True when the user dismissed the picker without choosing a photo.
  bool get cancelled => !unavailable && path == null;
}

/// Handles optional report photos.
///
/// Photos are copied into an app-managed directory
/// (`<application support dir>/images`) and only the file path is stored in
/// SQLite — image binaries never enter the report rows.
class ImageStorage {
  /// `image_picker` ships implementations for Android, iOS, web, Linux,
  /// macOS and Windows. Photos stay optional everywhere: if the picker
  /// fails at runtime, [pickAndStore] reports `unavailable` and the form
  /// still works without a photo.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  /// Opens the gallery picker and stores the chosen photo.
  static Future<ImagePickResult> pickAndStore() async {
    if (!isSupported) {
      return const ImagePickResult(unavailable: true);
    }
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) {
        return const ImagePickResult(); // User cancelled.
      }
      final dir = await _imagesDirectory();
      final extension = p.extension(picked.path);
      final safeExtension = extension.isEmpty ? '.jpg' : extension;
      final fileName =
          'report_${DateTime.now().millisecondsSinceEpoch}$safeExtension';
      final file = File(p.join(dir.path, fileName));
      final bytes = await picked.readAsBytes();
      await file.writeAsBytes(bytes);
      return ImagePickResult(path: file.path);
    } catch (error) {
      // Missing plugin, permission denial, corrupted file, …
      debugPrint('Image picking failed: $error');
      return const ImagePickResult(unavailable: true);
    }
  }

  /// Best-effort removal of a stored photo (used when a report is deleted).
  static Future<void> deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      debugPrint('Could not delete image file: $error');
    }
  }

  static Future<Directory> _imagesDirectory() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'images'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
