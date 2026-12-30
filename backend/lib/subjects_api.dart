import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_suggestion_api.dart';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

/// The values allowed in a subject's `type` field and in `?type=`.
const subjectTypes = {'school', 'skill'};

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

/// Builds the request handler for the Tutor Finder REST service.
///
/// Routes:
/// - `GET /health` returns `{"status": "ok"}`.
/// - `GET /subjects` returns every subject. `?type=school|skill` and
///   `?gradeLevel=...` narrow the list; both must match exactly.
///
/// [subjects] is the parsed content of `data/subjects.json`.
Handler buildHandler(
  List<Map<String, Object?>> subjects, {
  http.Client? aiClient,
  String? geminiApiKey,
  String geminiModel = 'gemini-3.8-flash',
}) {
  final client = aiClient ?? http.Client();
  final router = Router()
    ..get('/health', (Request request) => _json({'status': 'ok'}))
    ..post(
      '/ai/suggest',
      (Request request) => handleAiSuggestion(
        request,
        client: client,
        apiKey: geminiApiKey,
        model: geminiModel,
      ),
    )
    ..get('/subjects', (Request request) {
      final type = request.url.queryParameters['type'];
      final gradeLevel = request.url.queryParameters['gradeLevel'];
      if (type != null && !subjectTypes.contains(type)) {
        return _json({
          'error': 'type must be one of: ${subjectTypes.join(', ')}',
        }, status: 400);
      }
      final result = subjects
          .where((s) => type == null || s['type'] == type)
          .where((s) => gradeLevel == null || s['gradeLevel'] == gradeLevel)
          .toList();
      return _json(result);
    });

  return const Pipeline().addMiddleware(logRequests()).addHandler(router.call);
}

/// Parses and checks the subjects file, so a bad file stops the server at
/// start-up instead of sending bad data to the app.
List<Map<String, Object?>> parseSubjects(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! List) {
    throw const FormatException('subjects.json must contain a JSON array');
  }
  return [
    for (final (index, item) in decoded.indexed) _checkSubject(item, index),
  ];
}

Map<String, Object?> _checkSubject(Object? item, int index) {
  if (item is! Map<String, Object?>) {
    throw FormatException('subject $index is not a JSON object');
  }
  for (final field in const ['id', 'name', 'type', 'gradeLevel']) {
    final value = item[field];
    if (value is! String || value.isEmpty) {
      throw FormatException(
        'subject $index: "$field" must be a non-empty string',
      );
    }
  }
  if (!subjectTypes.contains(item['type'])) {
    throw FormatException('subject $index: unknown type "${item['type']}"');
  }
  return item;
}

Response _json(Object? body, {int status = 200}) =>
    Response(status, body: jsonEncode(body), headers: _jsonHeaders);
