import 'dart:convert';
import 'package:flutter/material.dart';

/// Image from a data: URL (picked in the merchant app) or an http(s) URL.
ImageProvider? remoteImage(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('data:')) {
    final i = url.indexOf(',');
    if (i < 0) return null;
    try {
      return MemoryImage(base64Decode(url.substring(i + 1)));
    } catch (_) {
      return null;
    }
  }
  return NetworkImage(url);
}
