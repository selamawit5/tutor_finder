import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/tutors/data/tutor_profile_json.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

void main() {
  final tutor = TutorProfile(
    userId: 'tutor-1',
    name: 'Sara',
    bio: 'Experienced mathematics tutor',
    educationStatus: EducationStatus.graduated,
    school: 'Addis Ababa University',
    fieldOfStudy: 'Computer Science',
    subjectIds: ['math', 'physics'],
    pricePerHour: 250.0,
    availability: ['Monday', 'Wednesday'],
    ratingAverage: 4.5,
    ratingCount: 10,
    photoUrl: 'https://example.com/sara.jpg',
  );

  test('converts TutorProfile to JSON and restores it correctly', () {
    final json = tutorProfileToJson(tutor);
    final restoredTutor = tutorProfileFromJson(json);

    expect(restoredTutor, equals(tutor));
  });

  test('preserves a null photoUrl', () {
    final tutorWithoutPhoto = TutorProfile(
      userId: 'tutor-2',
      name: 'Abel',
      bio: 'Physics tutor',
      educationStatus: EducationStatus.learning,
      school: 'Addis Ababa University',
      fieldOfStudy: 'Physics',
      subjectIds: ['physics'],
      pricePerHour: 150.0,
      availability: ['Friday'],
      ratingAverage: 0.0,
      ratingCount: 0,
    );

    final json = tutorProfileToJson(tutorWithoutPhoto);
    final restoredTutor = tutorProfileFromJson(json);

    expect(restoredTutor.photoUrl, isNull);
    expect(restoredTutor, equals(tutorWithoutPhoto));
  });
}
