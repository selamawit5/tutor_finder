import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

/// Handles POST /ai/suggest.
///
/// Only the student's problem description and available subject names are
/// sent to Gemini. Tutor profiles and student account details are not sent.
Future<Response> handleAiSuggestion(
  Request request, {
  required http.Client client,
  required String? apiKey,
  required String model,
}) async {
  if (apiKey == null || apiKey.trim().isEmpty) {
    return _jsonError(
      503,
      'Live AI suggestions are not configured. Use local suggestions.',
    );
  }

  late final Object? decoded;
  try {
    decoded = jsonDecode(await request.readAsString());
  } on FormatException {
    return _jsonError(400, 'Request body must be valid JSON.');
  }

  if (decoded is! Map<String, dynamic> ||
      decoded.keys.toSet().difference({'problem', 'subjects'}).isNotEmpty ||
      !decoded.containsKey('problem') ||
      !decoded.containsKey('subjects')) {
    return _jsonError(
      400,
      'Request must contain only "problem" and "subjects".',
    );
  }

  final rawProblem = decoded['problem'];
  final rawSubjects = decoded['subjects'];

  if (rawProblem is! String ||
      rawProblem.trim().isEmpty ||
      rawProblem.trim().length > 1000) {
    return _jsonError(400, 'problem must be 1–1000 characters.');
  }

  if (rawSubjects is! List ||
      rawSubjects.isEmpty ||
      rawSubjects.length > 50 ||
      rawSubjects.any((item) => item is! String || item.trim().isEmpty)) {
    return _jsonError(
      400,
      'subjects must be a list of 1–50 non-empty subject names.',
    );
  }

  final subjects = rawSubjects.map((item) => (item as String).trim()).toList();
  final uniqueSubjects = <String>{};
  for (final subject in subjects) {
    if (!uniqueSubjects.add(subject.toLowerCase())) {
      return _jsonError(400, 'subjects must not contain duplicates.');
    }
  }

  final prompt =
      '''
You help a student choose the most relevant subject for their learning problem.
Choose exactly one subject from this list:
${jsonEncode(subjects)}

Student's problem:
${rawProblem.trim()}

Return only a JSON object with exactly these fields:
{"subjectName":"one exact subject from the list","reason":"one short helpful sentence"}

Do not invent a subject. Do not include personal information.
''';

  try {
    final response = await client
        .post(
          Uri.https(
            'generativelanguage.googleapis.com',
            '/v1beta/models/$model:generateContent',
          ),
          headers: {
            'content-type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            'generationConfig': {
              'temperature': 0.2,
              'responseMimeType': 'application/json',
            },
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 429 || response.statusCode == 503) {
      return _jsonError(503, 'Live AI is temporarily unavailable.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return _jsonError(502, 'The live AI service returned an error.');
    }

    final providerBody = jsonDecode(response.body);
    if (providerBody is! Map<String, dynamic>) {
      return _jsonError(
        502,
        'The live AI service returned an invalid response.',
      );
    }

    final candidates = providerBody['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      return _jsonError(502, 'The live AI service returned no suggestion.');
    }

    final content = candidates.first is Map
        ? (candidates.first as Map)['content']
        : null;
    final parts = content is Map ? content['parts'] : null;
    final text = parts is List && parts.isNotEmpty && parts.first is Map
        ? (parts.first as Map)['text']
        : null;

    if (text is! String || text.trim().isEmpty) {
      return _jsonError(
        502,
        'The live AI service returned an invalid suggestion.',
      );
    }

    final suggestion = jsonDecode(text);
    if (suggestion is! Map<String, dynamic>) {
      return _jsonError(502, 'The live AI suggestion was not valid JSON.');
    }

    final returnedName = suggestion['subjectName'];
    final returnedReason = suggestion['reason'];

    if (returnedName is! String ||
        returnedReason is! String ||
        returnedReason.trim().isEmpty ||
        returnedReason.trim().length > 300) {
      return _jsonError(502, 'The live AI suggestion has invalid fields.');
    }

    String? canonicalName;
    for (final subject in subjects) {
      if (subject.toLowerCase() == returnedName.trim().toLowerCase()) {
        canonicalName = subject;
        break;
      }
    }

    if (canonicalName == null) {
      return _jsonError(
        502,
        'The live AI service suggested a subject outside the supplied list.',
      );
    }

    return Response.ok(
      jsonEncode({
        'subjectName': canonicalName,
        'reason': returnedReason.trim(),
      }),
      headers: _jsonHeaders,
    );
  } on TimeoutException {
    return _jsonError(504, 'The live AI service timed out.');
  } on http.ClientException {
    return _jsonError(502, 'Could not connect to the live AI service.');
  } on FormatException {
    return _jsonError(502, 'The live AI service returned invalid JSON.');
  }
}

Response _jsonError(int status, String message) => Response(
  status,
  body: jsonEncode({'error': message}),
  headers: _jsonHeaders,
);
