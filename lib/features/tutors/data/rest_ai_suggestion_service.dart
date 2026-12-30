import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/tutors/domain/ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

/// Requests a subject recommendation from the backend AI endpoint.
///
/// Only the problem description and subject names are sent.
/// Tutor profiles are matched locally and are never sent to the backend.
class RestAiSuggestionService implements AiSuggestionService {
  const RestAiSuggestionService({
    required this.client,
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client client;
  final Uri baseUrl;
  final Duration timeout;

  @override
  Future<AiSuggestionResult> suggest(
    String problem, {
    required List<TutorProfile> tutors,
    required List<Subject> subjects,
  }) async {
    final trimmedProblem = problem.trim();

    if (trimmedProblem.isEmpty || trimmedProblem.length > 1000) {
      throw const NetworkException(
        'Enter a problem between 1 and 1000 characters.',
      );
    }

    if (subjects.isEmpty) {
      throw const NetworkException(
        'No subjects are available for AI matching.',
      );
    }

    final uri = baseUrl.replace(
      path: '${baseUrl.path.replaceFirst(RegExp(r'/$'), '')}/ai/suggest',
    );

    final http.Response response;

    try {
      response = await client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'problem': trimmedProblem,
              'subjects': subjects.map((subject) => subject.name).toList(),
            }),
          )
          .timeout(timeout);
    } on TimeoutException catch (e) {
      throw NetworkException(
        'The AI suggestion request took too long.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw NetworkException(
        'Could not reach the AI suggestion service.',
        cause: e,
      );
    }

    if (response.statusCode != 200) {
      throw NetworkException(
        'The AI suggestion service is unavailable or returned an error.',
        statusCode: response.statusCode,
        cause: response.body,
      );
    }

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }

      final subjectName = decoded['subjectName'];
      final reason = decoded['reason'];

      if (subjectName is! String ||
          reason is! String ||
          subjectName.trim().isEmpty ||
          reason.trim().isEmpty ||
          reason.length > 300) {
        throw const FormatException('Invalid AI suggestion fields.');
      }

      Subject? matchedSubject;

      for (final subject in subjects) {
        if (subject.name.toLowerCase() == subjectName.trim().toLowerCase()) {
          matchedSubject = subject;
          break;
        }
      }

      if (matchedSubject == null) {
        throw const FormatException(
          'The AI returned a subject that was not supplied.',
        );
      }

      final matchedTutors =
          tutors
              .where((tutor) => tutor.subjectIds.contains(matchedSubject!.id))
              .toList()
            ..sort((a, b) => b.ratingAverage.compareTo(a.ratingAverage));

      return AiSuggestionResult(
        subjectName: matchedSubject.name,
        suggestedTutors: matchedTutors,
        reason: reason.trim(),
        source: AiSuggestionSource.live,
      );
    } on FormatException catch (e) {
      throw NetworkException(
        'The AI service sent a response in an unexpected format.',
        cause: e,
      );
    }
  }
}
