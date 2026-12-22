import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/tutors/data/subject_dto.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';

/// Loads subjects from the REST service's `GET /subjects`.
///
/// Every failure (no connection, timeout, a status other than 200, or JSON
/// in the wrong shape) is thrown as a [NetworkException].
class RestSubjectRepository implements SubjectRepository {
  RestSubjectRepository({
    required this.client,
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client client;
  final Uri baseUrl;
  final Duration timeout;

  @override
  Future<List<Subject>> getSubjects({
    SubjectType? type,
    String? gradeLevel,
  }) async {
    final query = {
      if (type != null) 'type': SubjectDto.toWireType(type),
      'gradeLevel': ?gradeLevel,
    };
    final uri = baseUrl.replace(
      path: '${baseUrl.path.replaceFirst(RegExp(r'/$'), '')}/subjects',
      queryParameters: query.isEmpty ? null : query,
    );

    final http.Response response;
    try {
      response = await client.get(uri).timeout(timeout);
    } on TimeoutException catch (e) {
      throw NetworkException(
        'The subject list took too long to load.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw NetworkException('Could not reach the subject service.', cause: e);
    }

    if (response.statusCode != 200) {
      throw NetworkException(
        'The subject service answered with an error.',
        statusCode: response.statusCode,
        cause: response.body,
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw FormatException('Expected a JSON array', response.body);
      }
      return [for (final item in decoded) SubjectDto.fromJson(item).toDomain()];
    } on FormatException catch (e) {
      throw NetworkException(
        'The subject service sent data in an unexpected format.',
        cause: e,
      );
    }
  }
}
