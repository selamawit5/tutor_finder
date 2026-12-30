import 'dart:io';

import 'package:http/http.dart' as http;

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
  final aiClient = http.Client();
  final geminiApiKey = Platform.environment['GEMINI_API_KEY'];
  final geminiModel =
      Platform.environment['GEMINI_MODEL'] ?? 'gemini-3.8-flash';

  // Listen on all interfaces so an emulator (10.0.2.2) or a phone on the
  // same Wi-Fi can reach the server.
  final server = await shelf_io.serve(
    buildHandler(
      subjects,
      aiClient: aiClient,
      geminiApiKey: geminiApiKey,
      geminiModel: geminiModel,
    ),
    InternetAddress.anyIPv4,
    port,
  );
  stdout.writeln(
    'Live AI: ${geminiApiKey == null || geminiApiKey.isEmpty ? 'not configured' : 'configured'}; '
    'model: $geminiModel',
  );
  stdout.writeln(
    'Serving ${subjects.length} subjects at '
    'http://${server.address.host}:${server.port}',
  );
}
