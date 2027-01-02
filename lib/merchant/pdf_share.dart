import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// ورقة جاهزة للطباعة: بيكسل بالعرض والطول، من غير قناة ألفا.
class PdfPageImage {
  const PdfPageImage(this.rgb, this.width, this.height);

  final Uint8List rgb;
  final int width;
  final int height;
}

/// يبني PDF بمقاس A4، كل صفحة فيها صورة الورقة اللي اتقفلت.
///
/// مفيش مكتبة PDF في المشروع، والـ PDF هنا بسيط جداً: صفحة + صورة واحدة
/// مضغوطة بـ Flate. النص كله متحوّل بيكسل، فالخط العربي بيطلع زي ما هو
/// مرسوم في التطبيق بالظبط من غير أي تشكيل أو خطوط مدمجة.
Uint8List buildImagePdf(List<PdfPageImage> pages, {double? rollWidthPt}) {
  const double a4W = 595.276;
  const double a4H = 841.89;
  final out = BytesBuilder();
  final total = 2 + pages.length * 3;
  final start = List<int>.filled(total + 1, 0);

  void write(String text) => out.add(ascii.encode(text));
  void begin(int id) {
    start[id] = out.length;
    write('$id 0 obj\n');
  }

  String num(double v) => v.toStringAsFixed(2);

  write('%PDF-1.4\n');
  out.add(Uint8List.fromList(const [0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]));

  begin(1);
  write('<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

  begin(2);
  final kids = [for (var i = 0; i < pages.length; i++) '${3 + i * 3} 0 R'].join(' ');
  write('<< /Type /Pages /Kids [$kids] /Count ${pages.length} >>\nendobj\n');

  for (var i = 0; i < pages.length; i++) {
    final pageId = 3 + i * 3;
    final contentId = pageId + 1;
    final imageId = pageId + 2;
    final img = pages[i];

    // رول حراري: عرض ثابت وطول على قد المحتوى. ورق عادي: A4 والمحتوى
    // بيتظبط جوّاه من غير ما يتقص.
    final pageW = rollWidthPt ?? a4W;
    final pageH = rollWidthPt == null
        ? a4H
        : rollWidthPt * img.height / img.width;
    final scale = rollWidthPt == null
        ? math.min(pageW / img.width, pageH / img.height)
        : pageW / img.width;
    final drawW = img.width * scale;
    final drawH = img.height * scale;
    final drawX = (pageW - drawW) / 2;
    final drawY = rollWidthPt == null ? (pageH - drawH) / 2 : 0.0;
    final content = 'q\n${num(drawW)} 0 0 ${num(drawH)} ${num(drawX)} ${num(drawY)} '
        'cm\n/Im0 Do\nQ\n';

    begin(pageId);
    write('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${num(pageW)} ${num(pageH)}] '
        '/Resources << /XObject << /Im0 $imageId 0 R >> /ProcSet [/PDF /ImageC] >> '
        '/Contents $contentId 0 R >>\nendobj\n');

    begin(contentId);
    final contentBytes = ascii.encode(content);
    write('<< /Length ${contentBytes.length} >>\nstream\n');
    out.add(contentBytes);
    write('endstream\nendobj\n');

    begin(imageId);
    final packed = <int>[...ZLibEncoder().encode(img.rgb), 0x0A];
    write('<< /Type /XObject /Subtype /Image /Width ${img.width} '
        '/Height ${img.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 '
        '/Filter /FlateDecode /Length ${packed.length} >>\nstream\n');
    out.add(packed);
    write('endstream\nendobj\n');
  }

  final xref = out.length;
  write('xref\n0 ${total + 1}\n');
  write('0000000000 65535 f \n');
  for (var id = 1; id <= total; id++) {
    write('${start[id].toString().padLeft(10, '0')} 00000 n \n');
  }
  write('trailer\n<< /Size ${total + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return out.takeBytes();
}

/// يصوّر ورقة من الشجرة على الشاشة ويحوّلها لصورة RGB جاهزة للـ PDF.
Future<PdfPageImage?> captureSheet(GlobalKey key,
    {double pixelRatio = 2.6}) async {
  final object = key.currentContext?.findRenderObject();
  if (object is! RenderRepaintBoundary) return null;
  if (object.debugNeedsPaint) {
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }
  final ui.Image image;
  try {
    image = await object.toImage(pixelRatio: pixelRatio);
  } catch (_) {
    return null;
  }
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (data == null) {
    image.dispose();
    return null;
  }
  final rgba = data.buffer.asUint8List();
  final width = image.width;
  final height = image.height;
  image.dispose();
  final rgb = Uint8List(width * height * 3);
  var out = 0;
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    final alpha = rgba[i + 3];
    if (alpha == 255) {
      rgb[out++] = rgba[i];
      rgb[out++] = rgba[i + 1];
      rgb[out++] = rgba[i + 2];
    } else {
      // الورقة بيضا، فأي شفافية بتتحسب على أبيض.
      final a = alpha / 255;
      rgb[out++] = (rgba[i] * a + 255 * (1 - a)).round().clamp(0, 255);
      rgb[out++] = (rgba[i + 1] * a + 255 * (1 - a)).round().clamp(0, 255);
      rgb[out++] = (rgba[i + 2] * a + 255 * (1 - a)).round().clamp(0, 255);
    }
  }
  return PdfPageImage(rgb, width, height);
}

/// يحفظ الملف في مجلد مؤقت ويفتح نافذة المشاركة (منها الطباعة أو الحفظ).
/// بيرجع المسار، أو null لو حصلت مشكلة.
Future<String?> sharePdfBytes(Uint8List bytes, String fileName) async {
  try {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/pdf')],
      subject: fileName,
    ));
    return file.path;
  } catch (error) {
    debugPrint('share pdf failed: $error');
    return null;
  }
}
