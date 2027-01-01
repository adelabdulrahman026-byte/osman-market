import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// An image ready to leave the phone.
class PreparedImage {
  const PreparedImage(
    this.bytes,
    this.extension,
    this.contentType, {
    this.converted = false,
  });

  final Uint8List bytes;
  final String extension;
  final String contentType;

  /// False when the conversion did not happen and these are the original
  /// bytes: the upload still goes ahead.
  final bool converted;
}

/// The widest a photo is kept at, per kind of picture.
const int kProductImageWidth = 1200;
const int kContentImageWidth = 1920;

/// Turns a picked image into WebP at a sensible width, and hands back the
/// original bytes untouched if anything at all goes wrong.
///
/// A merchant uploading a photo must never see the upload fail because the
/// conversion did, so this swallows every error and returns what it was given.
Future<PreparedImage> prepareImageForUpload(
  List<int> bytes, {
  required String originalExtension,
  required int maxWidth,
  int quality = 88,
}) async {
  final original = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  final ext = originalExtension.toLowerCase().replaceAll('jpeg', 'jpg');
  final fallback = PreparedImage(original, ext, _contentType(ext));
  if (kIsWeb) return fallback;
  try {
    final out = await FlutterImageCompress.compressWithList(
      original,
      minWidth: maxWidth,
      minHeight: maxWidth,
      quality: quality,
      format: CompressFormat.webp,
      // The phone's camera writes GPS and device tags into the file; none of
      // it belongs on a product photo, and dropping it makes the file smaller.
      keepExif: false,
    );
    if (out.isEmpty) return fallback;
    return PreparedImage(Uint8List.fromList(out), 'webp', 'image/webp',
        converted: true);
  } catch (error) {
    debugPrint('Image conversion to WebP failed, uploading the original: $error');
    return fallback;
  }
}

String _contentType(String extension) {
  switch (extension) {
    case 'png':
      return 'image/png';
    case 'webp':
      return 'image/webp';
    case 'gif':
      return 'image/gif';
    case 'heic':
      return 'image/heic';
    default:
      return 'image/jpeg';
  }
}
