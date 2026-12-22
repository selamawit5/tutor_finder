import 'package:tutor_finder/features/tutors/domain/subject.dart';

/// One subject as the REST service sends it in `GET /subjects`.
///
/// `type` is `"school"` or `"skill"` on the wire; [toDomain] maps it to
/// [SubjectType].
class SubjectDto {
  const SubjectDto({
    required this.id,
    required this.name,
    required this.type,
    required this.gradeLevel,
  });

  /// Reads one JSON object. Throws a [FormatException] if a field is missing,
  /// is not a non-empty string, or `type` is unknown.
  factory SubjectDto.fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      throw FormatException('Subject is not a JSON object', json);
    }
    final dto = SubjectDto(
      id: _requireString(json, 'id'),
      name: _requireString(json, 'name'),
      type: _requireString(json, 'type'),
      gradeLevel: _requireString(json, 'gradeLevel'),
    );
    if (!wireTypes.containsKey(dto.type)) {
      throw FormatException('Unknown subject type "${dto.type}"', json);
    }
    return dto;
  }

  /// Maps each wire value of `type` to its [SubjectType].
  static const wireTypes = {
    'school': SubjectType.schoolSubject,
    'skill': SubjectType.skill,
  };

  final String id;
  final String name;
  final String type;
  final String gradeLevel;

  /// The wire value of [type], used in the `?type=` query parameter.
  static String toWireType(SubjectType type) => switch (type) {
    SubjectType.schoolSubject => 'school',
    SubjectType.skill => 'skill',
  };

  Subject toDomain() => Subject(
    id: id,
    name: name,
    type: wireTypes[type]!,
    gradeLevel: gradeLevel,
  );

  static String _requireString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Subject field "$key" is missing or empty', json);
    }
    return value;
  }
}
