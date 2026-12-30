import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/tutors/data/rest_ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/domain/ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

const _subjects = [
  Subject(
    id: 'phy',
    name: 'Physics',
    type: SubjectType.schoolSubject,
    gradeLevel: 'Grade 11-12',
  ),
  Subject(
    id: 'math',
    name: 'Mathematics',
    type: SubjectType.schoolSubject,
    gradeLevel: 'Grade 9-12',
  ),
];

TutorProfile _tutor(String id, List<String> subjectIds, double rating) {
  return TutorProfile(
    userId: id,
    name: 'Tutor $id',
    bio: '',
    educationStatus: EducationStatus.graduated,
    school: 'University',
    fieldOfStudy: 'Education',
    subjectIds: subjectIds,
    pricePerHour: 200,
    availability: const [],
    ratingAverage: rating,
    ratingCount: 1,
  );
}

final _tutors = [
  _tutor('physicsLow', ['phy'], 4.1),
  _tutor('physicsBest', ['phy'], 4.9),
  _tutor('mathTutor', ['math'], 4.5),
];

void main() {
  group('RestAiSuggestionService', () {
    test(
      'sends only problem and subject names, then matches tutors locally',
      () async {
        late http.Request capturedRequest;

        final client = MockClient((request) async {
          capturedRequest = request;

          return http.Response(
            jsonEncode({
              'subjectName': 'physics',
              'reason': 'Your question involves Newtonian mechanics.',
            }),
            200,
          );
        });

        final service = RestAiSuggestionService(
          client: client,
          baseUrl: Uri.parse('http://localhost:8080'),
        );

        final result = await service.suggest(
          'I need help with Newton laws.',
          tutors: _tutors,
          subjects: _subjects,
        );

        expect(capturedRequest.method, 'POST');
        expect(capturedRequest.url.path, '/ai/suggest');

        final sentBody =
            jsonDecode(capturedRequest.body) as Map<String, dynamic>;

        expect(sentBody.keys.toSet(), {'problem', 'subjects'});
        expect(sentBody['problem'], 'I need help with Newton laws.');
        expect(sentBody['subjects'], ['Physics', 'Mathematics']);

        expect(result.source, AiSuggestionSource.live);
        expect(result.subjectName, 'Physics');
        expect(result.suggestedTutors.map((t) => t.userId).toList(), [
          'physicsBest',
          'physicsLow',
        ]);
        expect(result.reason, contains('Newtonian'));
      },
    );

    test('rejects a subject not included in the supplied subjects', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'subjectName': 'Biology',
            'reason': 'This is a biology question.',
          }),
          200,
        );
      });

      final service = RestAiSuggestionService(
        client: client,
        baseUrl: Uri.parse('http://localhost:8080'),
      );

      await expectLater(
        service.suggest(
          'Help me with biology.',
          tutors: _tutors,
          subjects: _subjects,
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('converts backend errors into NetworkException', () async {
      final client = MockClient((_) async {
        return http.Response('Service unavailable', 503);
      });

      final service = RestAiSuggestionService(
        client: client,
        baseUrl: Uri.parse('http://localhost:8080'),
      );

      await expectLater(
        service.suggest(
          'Help me with physics.',
          tutors: _tutors,
          subjects: _subjects,
        ),
        throwsA(
          isA<NetworkException>().having(
            (error) => error.statusCode,
            'statusCode',
            503,
          ),
        ),
      );
    });

    test('rejects malformed successful responses', () async {
      final client = MockClient((_) async {
        return http.Response('not valid JSON', 200);
      });

      final service = RestAiSuggestionService(
        client: client,
        baseUrl: Uri.parse('http://localhost:8080'),
      );

      await expectLater(
        service.suggest(
          'Help me with physics.',
          tutors: _tutors,
          subjects: _subjects,
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('rejects empty problem without making an HTTP request', () async {
      var requestMade = false;

      final client = MockClient((_) async {
        requestMade = true;
        return http.Response('{}', 200);
      });

      final service = RestAiSuggestionService(
        client: client,
        baseUrl: Uri.parse('http://localhost:8080'),
      );

      await expectLater(
        service.suggest('   ', tutors: _tutors, subjects: _subjects),
        throwsA(isA<NetworkException>()),
      );

      expect(requestMade, isFalse);
    });

    test(
      'rejects empty subject lists without making an HTTP request',
      () async {
        var requestMade = false;

        final client = MockClient((_) async {
          requestMade = true;
          return http.Response('{}', 200);
        });

        final service = RestAiSuggestionService(
          client: client,
          baseUrl: Uri.parse('http://localhost:8080'),
        );

        await expectLater(
          service.suggest(
            'Help me study.',
            tutors: _tutors,
            subjects: const [],
          ),
          throwsA(isA<NetworkException>()),
        );

        expect(requestMade, isFalse);
      },
    );
  });
}
