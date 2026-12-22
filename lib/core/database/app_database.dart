import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tutor_finder/features/tutors/data/tutor_profile_json.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

part 'app_database.g.dart';

// Stores each tutor's complete profile as JSON.
class CachedTutors extends Table {
  TextColumn get tutorId => text()();

  TextColumn get profileJson => text()();

  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {tutorId};
}

// Provides operations for cached tutors.
@DriftAccessor(tables: [CachedTutors])
class CachedTutorsDao extends DatabaseAccessor<AppDatabase>
    with _$CachedTutorsDaoMixin {
  CachedTutorsDao(super.db);

  Future<List<CachedTutor>> getAllCachedTutors() {
    return select(cachedTutors).get();
  }

  Future<CachedTutor?> getTutorById(String tutorId) {
    return (select(
      cachedTutors,
    )..where((tutor) => tutor.tutorId.equals(tutorId))).getSingleOrNull();
  }

  Future<void> insertOrUpdateTutor(CachedTutorsCompanion tutor) async {
    await into(cachedTutors).insertOnConflictUpdate(tutor);
  }

  Future<void> cacheTutorProfile(TutorProfile tutor) async {
    await insertOrUpdateTutor(
      CachedTutorsCompanion.insert(
        tutorId: tutor.userId,
        profileJson: tutorProfileToJson(tutor),
      ),
    );
  }

  Future<TutorProfile?> getTutorProfileById(String tutorId) async {
    final cachedTutor = await getTutorById(tutorId);

    if (cachedTutor == null) {
      return null;
    }

    return tutorProfileFromJson(cachedTutor.profileJson);
  }

  Future<List<TutorProfile>> getAllTutorProfiles() async {
    final cachedTutors = await getAllCachedTutors();

    return cachedTutors
        .map((cachedTutor) => tutorProfileFromJson(cachedTutor.profileJson))
        .toList();
  }

  Future<int> deleteAllCachedTutors() {
    return delete(cachedTutors).go();
  }

  Stream<List<CachedTutor>> watchAllCachedTutors() {
    return select(cachedTutors).watch();
  }
}

// Main application database.
@DriftDatabase(tables: [CachedTutors], daos: [CachedTutorsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;
}

// Opens the local SQLite database.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(p.join(directory.path, 'tutor_finder.sqlite'));

    return NativeDatabase.createInBackground(file);
  });
}
