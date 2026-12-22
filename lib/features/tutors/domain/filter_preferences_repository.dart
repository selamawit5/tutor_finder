import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';

/// Persists the user's last search/filter state locally across app restarts.
abstract interface class FilterPreferencesRepository {
  Future<TutorFilter> getLastFilter();

  Future<void> saveLastFilter(TutorFilter filter);

  Future<void> clearFilter();
}
