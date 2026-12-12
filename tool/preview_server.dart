// Tiny static server for the built web app, used to capture a visual preview.
//
//   dart run tool/preview_server.dart [port]
//
// Serves `build/web` at http://localhost:<port> (default 8090).
import 'dart:io';

const _mime = <String, String>{
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript',
  '.mjs': 'application/javascript',
  '.json': 'application/json',
  '.css': 'text/css',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.otf': 'font/otf',
  '.ttf': 'font/ttf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
};

Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.parse(args.first) : 8090;
  final root = Directory('build/web');
  if (!root.existsSync()) {
    stderr.writeln('build/web not found. Run `flutter build web --release` first.');
    exit(1);
  }

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Preview ready at http://localhost:$port');

  await for (final request in server) {
    var path = request.uri.path;
    if (path == '/') path = '/index.html';
    final file = File('${root.path}${path.replaceAll('/', Platform.pathSeparator)}');
    if (file.existsSync()) {
      final ext = path.contains('.') ? path.substring(path.lastIndexOf('.')) : '';
      request.response.headers.contentType =
          ContentType.parse(_mime[ext] ?? 'application/octet-stream');
      await request.response.addStream(file.openRead());
    } else {
      // SPA fallback.
      final index = File('${root.path}/index.html');
      request.response.headers.contentType = ContentType.html;
      await request.response.addStream(index.openRead());
    }
    await request.response.close();
  }
}
