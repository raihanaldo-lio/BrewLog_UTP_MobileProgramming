import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Shrinks photos so they fit comfortably in browser localStorage (~5 MB total).
/// Pure Dart (package:image), so it works on Flutter Web without any plugin.
class PhotoService {
  const PhotoService._();

  static const int maxEdge = 960;
  static const int jpegQuality = 78;

  /// Returns JPEG bytes, or null when [raw] is not a readable image.
  static Uint8List? prepare(
    Uint8List raw, {
    int maxEdge = maxEdge,
    int quality = jpegQuality,
  }) {
    final decoded = img.decodeImage(raw);
    if (decoded == null) return null;

    var image = img.bakeOrientation(decoded);
    final longest = image.width > image.height ? image.width : image.height;
    if (longest > maxEdge) {
      image = image.width >= image.height
          ? img.copyResize(image, width: maxEdge)
          : img.copyResize(image, height: maxEdge);
    }
    return Uint8List.fromList(img.encodeJpg(image, quality: quality));
  }
}
