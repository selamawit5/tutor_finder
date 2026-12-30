import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:tutor_finder/core/config/app_config.dart';
import 'package:tutor_finder/features/tutors/data/rest_ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/data/rest_subject_repository.dart';
import 'package:tutor_finder/features/tutors/domain/ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final subjectRepositoryProvider = Provider<SubjectRepository>(
  (ref) => RestSubjectRepository(
    client: ref.watch(httpClientProvider),
    baseUrl: Uri.parse(AppConfig.restBaseUrl),
  ),
);

/// Subjects and skills from the REST service.
///
/// Automatic retry is off: the screen shows the error and a Retry button,
/// which invalidates this provider.
final remoteSubjectsProvider = FutureProvider<List<Subject>>(
  (ref) => ref.watch(subjectRepositoryProvider).getSubjects(),
  retry: (_, _) => null,
);

/// Live AI service using the same REST endpoint configuration and HTTP client.
final liveAiSuggestionServiceProvider = Provider<AiSuggestionService>(
  (ref) => RestAiSuggestionService(
    client: ref.watch(httpClientProvider),
    baseUrl: Uri.parse(AppConfig.restBaseUrl),
  ),
);
