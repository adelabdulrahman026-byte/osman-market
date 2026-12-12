import 'dart:io';

import 'package:flutter/material.dart';

/// Mobile/desktop: render a product photo from a local file path (demo mode).
Widget fileProductImage(String path, {required Widget Function() fallback}) {
  return Image.file(
    File(path),
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => fallback(),
  );
}
