import 'package:flutter/foundation.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

/// Identifies how a suggestion was generated.
enum AiSuggestionSource { live, local }

/// What the AI suggests for a student's problem description.
@immutable
class AiSuggestionResult {
  const AiSuggestionResult({
    required this.subjectName,
    required this.suggestedTutors,
    required this.reason,
    this.source = AiSuggestionSource.local,
  });

  /// The matched subject, or null when no subject matched.
  final String? subjectName;

  final List<TutorProfile> suggestedTutors;
  final String reason;

  /// Live means the backend model generated the suggestion.
  /// Local means the app's keyword matcher generated it.
  final AiSuggestionSource source;

  bool get hasMatch => subjectName != null;
}

/// Generates a subject suggestion from a student's problem description.
abstract interface class AiSuggestionService {
  Future<AiSuggestionResult> suggest(
    String problem, {
    required List<TutorProfile> tutors,
    required List<Subject> subjects,
  });
}
