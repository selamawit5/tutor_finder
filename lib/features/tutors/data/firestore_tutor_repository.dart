import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_repository.dart';

/// Firestore-backed tutor repository.
///
/// Tutor profiles are stored in `tutorProfiles/{userId}`.
/// Subjects remain locally supplied because the existing repository contract
/// exposes them synchronously and subjects are served separately.
class FirestoreTutorRepository implements TutorRepository {
  FirestoreTutorRepository({
    required FirebaseFirestore firestore,
    List<Subject>? subjects,
  }) : this._(firestore, subjects ?? seedSubjects);

  FirestoreTutorRepository._(this._firestore, List<Subject> subjects)
    : _subjects = List<Subject>.unmodifiable(subjects);

  final FirebaseFirestore _firestore;
  final List<Subject> _subjects;

  CollectionReference<Map<String, dynamic>> get _tutorProfiles =>
      _firestore.collection('tutorProfiles');

  @override
  Stream<List<TutorProfile>> watchTutors() {
    return _tutorProfiles.snapshots().map(
      (snapshot) =>
          List<TutorProfile>.unmodifiable(snapshot.docs.map(_fromDocument)),
    );
  }

  @override
  Future<List<TutorProfile>> getTutors() async {
    final snapshot = await _tutorProfiles.get();

    return List<TutorProfile>.unmodifiable(snapshot.docs.map(_fromDocument));
  }

  @override
  List<Subject> getSubjects() => _subjects;

  @override
  Future<TutorProfile?> getTutorById(String tutorId) async {
    final snapshot = await _tutorProfiles.doc(tutorId).get();

    if (!snapshot.exists) {
      return null;
    }

    return _fromDocument(snapshot);
  }

  @override
  Future<TutorProfile> updateTutorProfile(TutorProfile profile) async {
    final reference = _tutorProfiles.doc(profile.userId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw StateError('No tutor with id ${profile.userId}');
      }

      transaction.set(reference, _toFirestore(profile));
    });

    return profile;
  }

  @override
  Future<TutorProfile> upsertTutorProfile(TutorProfile profile) async {
    await _tutorProfiles.doc(profile.userId).set(_toFirestore(profile));

    return profile;
  }

  TutorProfile _fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();

    if (data == null) {
      throw FormatException('Tutor profile ${document.id} contains no data.');
    }

    final educationStatusName = _requiredString(data, 'educationStatus');

    final matchingStatuses = EducationStatus.values.where(
      (status) => status.name == educationStatusName,
    );

    if (matchingStatuses.isEmpty) {
      throw FormatException(
        'Invalid educationStatus "$educationStatusName" '
        'for tutor ${document.id}.',
      );
    }

    return TutorProfile(
      userId: _requiredString(data, 'userId'),
      name: _requiredString(data, 'name'),
      bio: _requiredString(data, 'bio'),
      educationStatus: matchingStatuses.first,
      school: _requiredString(data, 'school'),
      fieldOfStudy: _requiredString(data, 'fieldOfStudy'),
      subjectIds: _requiredStringList(data, 'subjectIds'),
      pricePerHour: _requiredDouble(data, 'pricePerHour'),
      availability: _requiredStringList(data, 'availability'),
      ratingAverage: _requiredDouble(data, 'ratingAverage'),
      ratingCount: _requiredInt(data, 'ratingCount'),
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> _toFirestore(TutorProfile profile) {
    return {
      'userId': profile.userId,
      'name': profile.name,
      'bio': profile.bio,
      'educationStatus': profile.educationStatus.name,
      'school': profile.school,
      'fieldOfStudy': profile.fieldOfStudy,
      'subjectIds': profile.subjectIds,
      'pricePerHour': profile.pricePerHour,
      'availability': profile.availability,
      'ratingAverage': profile.ratingAverage,
      'ratingCount': profile.ratingCount,
      'photoUrl': profile.photoUrl,
    };
  }

  String _requiredString(Map<String, dynamic> data, String field) {
    final value = data[field];

    if (value is String) {
      return value;
    }

    throw FormatException('Tutor profile field "$field" must be a string.');
  }

  List<String> _requiredStringList(Map<String, dynamic> data, String field) {
    final value = data[field];

    if (value is List && value.every((item) => item is String)) {
      return List<String>.unmodifiable(value.cast<String>());
    }

    throw FormatException(
      'Tutor profile field "$field" must be a list of strings.',
    );
  }

  double _requiredDouble(Map<String, dynamic> data, String field) {
    final value = data[field];

    if (value is num) {
      return value.toDouble();
    }

    throw FormatException('Tutor profile field "$field" must be numeric.');
  }

  int _requiredInt(Map<String, dynamic> data, String field) {
    final value = data[field];

    if (value is int) {
      return value;
    }

    throw FormatException('Tutor profile field "$field" must be an integer.');
  }
}
