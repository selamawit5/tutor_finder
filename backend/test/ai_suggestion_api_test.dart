import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:tutor_finder_backend/subjects_api.dart';

const _subjects = [
  {'id': 's1', 'name': 'Physics', 'type': 'school', 'gradeLevel': 'Grade 11'},
  {
    'id': 's2',
    'name': 'Mathematics',
    'type': 'school',
    'gradeLevel': 'Grade 11',
  },
];

Future<(int, Map<String, dynamic>)> _post({
  Object? body,
  String? apiKey = 'test-key',
  http.Client? client,
}) async {
  final handler = buildHandler(
    _subjects,
    aiClient: client,
    geminiApiKey: apiKey,
  );
  final response = await handler(
    Request(
      'POST',
      Uri.parse('http://localhost/ai/suggest'),
      body: jsonEncode(body),
    ),
  );
  return (
    response.statusCode,
    jsonDecode(await response.readAsString()) as Map<String, dynamic>,
  );
}

http.Response _geminiResponse(String subject, String reason) {
  return http.Response(
    jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {
                'text': jsonEncode({'subjectName': subject, 'reason': reason}),
              },
            ],
          },
        },
      ],
    }),
    200,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  const validBody = {
    'problem': 'I find motion and forces difficult.',
    'subjects': ['Physics', 'Mathematics'],
  };

  test('returns a validated Gemini subject suggestion', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'generativelanguage.googleapis.com');
      expect(request.headers['x-goog-api-key'], 'test-key');

      final sentBody = jsonDecode(request.body) as Map<String, dynamic>;
      final prompt = sentBody['contents'][0]['parts'][0]['text'] as String;
      expect(prompt, contains('I find motion and forces difficult.'));
      expect(prompt, contains('Physics'));
      expect(prompt, contains('Mathematics'));

      return _geminiResponse('physics', 'Physics covers motion and forces.');
    });

    final (status, body) = await _post(body: validBody, client: client);
    expect(status, 200);
    expect(body, {
      'subjectName': 'Physics',
      'reason': 'Physics covers motion and forces.',
    });
  });

  test('rejects malformed JSON request shape', () async {
    final (status, body) = await _post(body: {'problem': 'Help'});
    expect(status, 400);
    expect(body['error'], isA<String>());
  });

  test('rejects extra fields so personal data is not accepted', () async {
    final (status, _) = await _post(
      body: {...validBody, 'email': 'student@example.com'},
    );
    expect(status, 400);
  });

  test('rejects empty problem and invalid subjects', () async {
    expect(
      (await _post(
        body: {
          'problem': ' ',
          'subjects': ['Physics'],
        },
      )).$1,
      400,
    );
    expect((await _post(body: {'problem': 'Help', 'subjects': []})).$1, 400);
    expect(
      (await _post(
        body: {
          'problem': 'Help',
          'subjects': ['Physics', ' physics '],
        },
      )).$1,
      400,
    );
  });

  test('returns 503 when Gemini API key is not configured', () async {
    final (status, body) = await _post(body: validBody, apiKey: null);
    expect(status, 503);
    expect(body['error'], contains('not configured'));
  });

  test('rejects a subject that Gemini was not given', () async {
    final client = MockClient(
      (_) async => _geminiResponse('Biology', 'Study biology.'),
    );
    final (status, _) = await _post(body: validBody, client: client);
    expect(status, 502);
  });

  test('maps Gemini upstream errors to 502', () async {
    final client = MockClient(
      (_) async => http.Response('upstream error', 500),
    );
    final (status, _) = await _post(body: validBody, client: client);
    expect(status, 502);
  });

  test('maps Gemini timeout to 504', () async {
    final client = MockClient((_) async {
      throw TimeoutException('test timeout');
    });
    final (status, _) = await _post(body: validBody, client: client);
    expect(status, 504);
  });
}
