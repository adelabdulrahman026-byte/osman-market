import 'package:flutter/material.dart';

/// Web/stub: local file paths can't be loaded, so always fall back.
Widget fileProductImage(String path, {required Widget Function() fallback}) =>
    fallback();
