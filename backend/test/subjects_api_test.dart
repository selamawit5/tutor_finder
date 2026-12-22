import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:tutor_finder_backend/subjects_api.dart';

const _subjects = [
  {
    'id': 's1',
    'name': 'Physics',
    'type': 'school',
    'gradeLevel': 'Grade 11-12',
  },
  {
    'id': 's3',
    'name': 'Mathematics',
    'type': 'school',
    'gradeLevel': 'Grade 9-12',
  },
  {
    'id': 's5',
    'name': 'Python Programming',
    'type': 'skill',
    'gradeLevel': 'Beginner',
  },
];

Future<(int, Object?)> _get(String path) async {
  final handler = buildHandler(_subjects);
  final response = await handler(
    Request('GET', Uri.parse('http://localhost$path')),
  );
  return (response.statusCode, jsonDecode(await response.readAsString()));
}

List<Object?> _ids(Object? body) =>
    (body! as List).map((s) => (s as Map)['id']).toList();

void main() {
  test('GET /health returns ok', () async {
    final (status, body) = await _get('/health');
    expect(status, 200);
    expect(body, {'status': 'ok'});
  });

  test('GET /subjects returns every subject', () async {
    final (status, body) = await _get('/subjects');
    expect(status, 200);
    expect(_ids(body), ['s1', 's3', 's5']);
  });

  test('GET /subjects filters by type and gradeLevel', () async {
    expect(_ids((await _get('/subjects?type=skill')).$2), ['s5']);
    expect(_ids((await _get('/subjects?gradeLevel=Grade%2011-12')).$2), ['s1']);
    expect(
      _ids((await _get('/subjects?type=school&gradeLevel=Beginner')).$2),
      isEmpty,
    );
  });

  test('GET /subjects rejects an unknown type with 400', () async {
    final (status, body) = await _get('/subjects?type=sport');
    expect(status, 400);
    expect((body! as Map)['error'], contains('type must be one of'));
  });

  test('unknown routes return 404', () async {
    final response = await buildHandler(_subjects)(
      Request('GET', Uri.parse('http://localhost/nope')),
    );
    expect(response.statusCode, 404);
  });

  group('parseSubjects', () {
    test('accepts the shipped data/subjects.json', () {
      final source = File('data/subjects.json').readAsStringSync();
      expect(parseSubjects(source), hasLength(5));
    });

    test('rejects a missing field, an unknown type and a non-array', () {
      expect(
        () => parseSubjects('[{"id": "a", "name": "X", "type": "school"}]'),
        throwsFormatException,
      );
      expect(
        () => parseSubjects(
          '[{"id": "a", "name": "X", "type": "sport", "gradeLevel": "G"}]',
        ),
        throwsFormatException,
      );
      expect(() => parseSubjects('{}'), throwsFormatException);
    });
  });
}
