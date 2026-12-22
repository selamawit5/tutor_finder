import 'dart:convert';

import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

/// Converts a TutorProfile into a JSON string for local storage.
String tutorProfileToJson(TutorProfile tutor) {
  return jsonEncode({
    'userId': tutor.userId,
    'name': tutor.name,
    'bio': tutor.bio,
    'educationStatus': tutor.educationStatus.name,
    'school': tutor.school,
    'fieldOfStudy': tutor.fieldOfStudy,
    'subjectIds': tutor.subjectIds,
    'pricePerHour': tutor.pricePerHour,
    'availability': tutor.availability,
    'ratingAverage': tutor.ratingAverage,
    'ratingCount': tutor.ratingCount,
    'photoUrl': tutor.photoUrl,
  });
}

/// Restores a TutorProfile from its stored JSON string.
TutorProfile tutorProfileFromJson(String json) {
  final data = jsonDecode(json) as Map<String, dynamic>;

  return TutorProfile(
    userId: data['userId'] as String,
    name: data['name'] as String,
    bio: data['bio'] as String,
    educationStatus: EducationStatus.values.byName(
      data['educationStatus'] as String,
    ),
    school: data['school'] as String,
    fieldOfStudy: data['fieldOfStudy'] as String,
    subjectIds: List<String>.from(data['subjectIds'] as List),
    pricePerHour: (data['pricePerHour'] as num).toDouble(),
    availability: List<String>.from(data['availability'] as List),
    ratingAverage: (data['ratingAverage'] as num).toDouble(),
    ratingCount: data['ratingCount'] as int,
    photoUrl: data['photoUrl'] as String?,
  );
}
