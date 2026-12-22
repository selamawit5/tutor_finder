import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/tutors/data/subject_dto.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';

void main() {
  test('maps a school subject to the domain model', () {
    final subject = SubjectDto.fromJson({
      'id': 's1',
      'name': 'Physics',
      'type': 'school',
      'gradeLevel': 'Grade 11-12',
    }).toDomain();

    expect(
      subject,
      const Subject(
        id: 's1',
        name: 'Physics',
        type: SubjectType.schoolSubject,
        gradeLevel: 'Grade 11-12',
      ),
    );
  });

  test('maps "skill" to SubjectType.skill', () {
    final subject = SubjectDto.fromJson({
      'id': 's5',
      'name': 'Python Programming',
      'type': 'skill',
      'gradeLevel': 'Beginner',
    }).toDomain();

    expect(subject.type, SubjectType.skill);
  });

  test('toWireType is the reverse of the wire mapping', () {
    for (final type in SubjectType.values) {
      expect(SubjectDto.wireTypes[SubjectDto.toWireType(type)], type);
    }
  });

  test('rejects JSON that is not an object', () {
    expect(() => SubjectDto.fromJson('Physics'), throwsFormatException);
    expect(() => SubjectDto.fromJson(null), throwsFormatException);
  });

  test('rejects a missing, empty or non-string field', () {
    const valid = {
      'id': 's1',
      'name': 'Physics',
      'type': 'school',
      'gradeLevel': 'Grade 11-12',
    };
    for (final field in valid.keys) {
      expect(
        () => SubjectDto.fromJson({...valid}..remove(field)),
        throwsFormatException,
        reason: 'missing $field',
      );
      expect(
        () => SubjectDto.fromJson({...valid, field: ''}),
        throwsFormatException,
        reason: 'empty $field',
      );
      expect(
        () => SubjectDto.fromJson({...valid, field: 42}),
        throwsFormatException,
        reason: 'non-string $field',
      );
    }
  });

  test('rejects an unknown type', () {
    expect(
      () => SubjectDto.fromJson({
        'id': 's9',
        'name': 'Football',
        'type': 'sport',
        'gradeLevel': 'All Levels',
      }),
      throwsFormatException,
    );
  });
}
