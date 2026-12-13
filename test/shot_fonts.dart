// Fonts for the shot tests. The Arabic text comes from the app's own assets, so
// it is always there. The Material icon font lives inside the Flutter SDK,
// whose path is different on every machine, so it is found at runtime and the
// shots simply go ahead without it when it cannot be found - a runner that has
// no icons still runs the test instead of failing on a path.
import 'dart:io';

import 'package:flutter/services.dart';

Future<ByteData> _bytes(String path) async =>
    ByteData.view(Uint8List.fromList(await File(path).readAsBytes()).buffer);

/// Loads the app's Tajawal family and, when it can be found, the Material icon
/// font. Returns whether the icon font was loaded.
Future<bool> loadShotFonts({String assetsRoot = 'assets/fonts'}) async {
  final tajawal = FontLoader('Tajawal');
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    final file = File('$assetsRoot/Tajawal-$weight.ttf');
    if (await file.exists()) tajawal.addFont(_bytes(file.path));
  }
  await tajawal.load();

  final icons = findMaterialIconsFont();
  if (icons == null) return false;
  final loader = FontLoader('MaterialIcons')..addFont(_bytes(icons));
  await loader.load();
  return true;
}

/// The Material icon font inside the Flutter SDK, or null when this machine has
/// no SDK we can find.
String? findMaterialIconsFont() {
  const relative =
      'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final roots = <String>[
    if (Platform.environment['FLUTTER_ROOT'] != null)
      Platform.environment['FLUTTER_ROOT']!,
    if (_rootFromExecutable() != null) _rootFromExecutable()!,
  ];
  for (final root in roots) {
    final candidate = File('$root/$relative');
    if (candidate.existsSync()) return candidate.path;
  }
  // Any SDK shape: walk up from the running binary looking for the file.
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate = File('${dir.path}/$relative');
    if (candidate.existsSync()) return candidate.path;
    dir = dir.parent;
  }
  return null;
}

/// The Flutter SDK root implied by the running binary, when it lives in one.
String? _rootFromExecutable() {
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    if (Directory('${dir.path}/bin/cache/artifacts').existsSync()) {
      return dir.path;
    }
    dir = dir.parent;
  }
  return null;
}
