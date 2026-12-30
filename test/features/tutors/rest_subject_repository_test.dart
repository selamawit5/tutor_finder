import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/tutors/data/rest_subject_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';

const _body = [
  {
    'id': 's1',
    'name': 'Physics',
    'type': 'school',
    'gradeLevel': 'Grade 11-12',
  },
  {
    'id': 's5',
    'name': 'Python Programming',
    'type': 'skill',
    'gradeLevel': 'Beginner',
  },
];

RestSubjectRepository _repository(
  MockClientHandler handler, {
  String baseUrl = 'http://test.local:8080',
  Duration timeout = const Duration(seconds: 10),
}) => RestSubjectRepository(
  client: MockClient(handler),
  baseUrl: Uri.parse(baseUrl),
  timeout: timeout,
);

TypeMatcher<NetworkException> _networkException(String messagePart) =>
    isA<NetworkException>().having(
      (e) => e.message,
      'message',
      contains(messagePart),
    );

void main() {
  test('200 response is parsed into domain subjects', () async {
    final repository = _repository(
      (_) async => http.Response(jsonEncode(_body), 200),
    );

    final subjects = await repository.getSubjects();

    expect(subjects.map((s) => s.id), ['s1', 's5']);
    expect(subjects.first.type, SubjectType.schoolSubject);
    expect(subjects.last.type, SubjectType.skill);
  });

  test('requests /subjects with no query when no filter is given', () async {
    late Uri requested;
    final repository = _repository((request) async {
      requested = request.url;
      return http.Response('[]', 200);
    });

    await repository.getSubjects();

    expect(requested.toString(), 'http://test.local:8080/subjects');
  });

  test('sends type and gradeLevel as query parameters', () async {
    late Uri requested;
    final repository = _repository((request) async {
      requested = request.url;
      return http.Response('[]', 200);
    }, baseUrl: 'http://test.local:8080/api/');

    await repository.getSubjects(
      type: SubjectType.skill,
      gradeLevel: 'Grade 11-12',
    );

    expect(requested.path, '/api/subjects');
    expect(requested.queryParameters, {
      'type': 'skill',
      'gradeLevel': 'Grade 11-12',
    });
  });

  test('a 500 response throws NetworkException with the status code', () async {
    final repository = _repository(
      (_) async => http.Response('{"error": "boom"}', 500),
    );

    await expectLater(
      repository.getSubjects(),
      throwsA(
        _networkException('answered with an error')
            .having((e) => e.statusCode, 'statusCode', 500),
      ),
    );
  });

  test('a 400 for an unknown type throws NetworkException', () async {
    final repository = _repository(
      (_) async => http.Response('{"error": "unknown type"}', 400),
    );

    await expectLater(
      repository.getSubjects(type: SubjectType.skill),
      throwsA(
        _networkException('answered with an error')
            .having((e) => e.statusCode, 'statusCode', 400),
      ),
    );
  });

  test('malformed JSON throws NetworkException', () async {
    final repository = _repository((_) async => http.Response('not json', 200));

    await expectLater(
      repository.getSubjects(),
      throwsA(_networkException('unexpected format')),
    );
  });

  test('JSON that is not a list of subjects throws NetworkException', () async {
    final notAList = _repository(
      (_) async => http.Response('{"id": "s1"}', 200),
    );
    final badItem = _repository(
      (_) async => http.Response('[{"id": "s1", "name": "Physics"}]', 200),
    );

    await expectLater(
      notAList.getSubjects(),
      throwsA(_networkException('unexpected format')),
    );
    await expectLater(
      badItem.getSubjects(),
      throwsA(_networkException('unexpected format')),
    );
  });

  test('a slow server throws NetworkException after the timeout', () async {
    final never = Completer<http.Response>();
    final repository = _repository(
      (_) => never.future,
      timeout: const Duration(milliseconds: 10),
    );

    await expectLater(
      repository.getSubjects(),
      throwsA(
        _networkException('too long')
            .having((e) => e.cause, 'cause', isA<TimeoutException>()),
      ),
    );
  });

  test('a connection error throws NetworkException', () async {
    final repository = _repository(
      (_) async => throw http.ClientException('Connection refused'),
    );

    await expectLater(
      repository.getSubjects(),
      throwsA(_networkException('Could not reach')),
    );
  });
}
