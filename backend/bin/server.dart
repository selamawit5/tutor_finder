import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:tutor_finder_backend/subjects_api.dart';

/// Starts the REST service.
///
/// Run from the `backend/` folder: `dart run bin/server.dart`.
/// Set `PORT` to change the port (default 8080).
Future<void> main() async {
  final file = File.fromUri(Platform.script.resolve('../data/subjects.json'));
  final subjects = parseSubjects(await file.readAsString());
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;

  // Listen on all interfaces so an emulator (10.0.2.2) or a phone on the
  // same Wi-Fi can reach the server.
  final server = await shelf_io.serve(
    buildHandler(subjects),
    InternetAddress.anyIPv4,
    port,
  );
  stdout.writeln(
    'Serving ${subjects.length} subjects at '
    'http://${server.address.host}:${server.port}',
  );
}
