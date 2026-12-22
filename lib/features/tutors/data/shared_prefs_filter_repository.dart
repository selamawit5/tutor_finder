import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutor_finder/features/tutors/domain/filter_preferences_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';

class SharedPrefsFilterRepository implements FilterPreferencesRepository {
  SharedPrefsFilterRepository(this._preferences);

  final SharedPreferences _preferences;

  static const String _filterKey = 'last_tutor_filter';

  @override
  Future<TutorFilter> getLastFilter() async {
    final savedJson = _preferences.getString(_filterKey);

    if (savedJson == null) {
      return const TutorFilter();
    }

    try {
      final data = jsonDecode(savedJson) as Map<String, dynamic>;

      final savedType = data['selectedType'] as String?;

      return TutorFilter(
        searchQuery: data['searchQuery'] as String? ?? '',
        selectedSubjectId: data['selectedSubjectId'] as String?,
        selectedType: savedType == null
            ? null
            : SubjectType.values.byName(savedType),
        selectedGrade: data['selectedGrade'] as String?,
      );
    } catch (_) {
      // Return default filters if saved data is invalid.
      return const TutorFilter();
    }
  }

  @override
  Future<void> saveLastFilter(TutorFilter filter) async {
    final data = {
      'searchQuery': filter.searchQuery,
      'selectedSubjectId': filter.selectedSubjectId,
      'selectedType': filter.selectedType?.name,
      'selectedGrade': filter.selectedGrade,
    };

    await _preferences.setString(_filterKey, jsonEncode(data));
  }

  @override
  Future<void> clearFilter() async {
    await _preferences.remove(_filterKey);
  }
}
