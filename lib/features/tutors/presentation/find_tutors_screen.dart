import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/theme/app_theme.dart';
import 'package:tutor_finder/core/theme/responsive_body.dart';
import 'package:tutor_finder/core/utils/initials.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/presentation/ai_suggestion_box.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_filter_bar.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class FindTutorsScreen extends ConsumerStatefulWidget {
  const FindTutorsScreen({super.key});

  @override
  ConsumerState<FindTutorsScreen> createState() => _FindTutorsScreenState();
}

class _FindTutorsScreenState extends ConsumerState<FindTutorsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(tutorFilterProvider).searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tutorsAsync = ref.watch(tutorsProvider);
    final tutors = ref.watch(filteredTutorsProvider);
    final filter = ref.watch(tutorFilterProvider);
    // The saved filter loads after initState, so keep the field in sync.
    ref.listen(tutorFilterProvider.select((f) => f.searchQuery), (_, query) {
      if (_searchController.text != query) _searchController.text = query;
    });
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final starColor =
        theme.extension<AppStatusColors>()?.ratingStar ?? colors.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Tutors'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) {
                context.go('/auth');
              }
            },
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Find the right tutor for you',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Search for tutors by name, subject, or school.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _searchController,
              onChanged: (value) {
                ref.read(tutorFilterProvider.notifier).setSearchQuery(value);
              },
              decoration: const InputDecoration(
                hintText: 'Search tutors or subjects...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),

            const AiSuggestionBox(),
            const SizedBox(height: 20),

            Text('Tutor type', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: filter.selectedType == null,
                  onSelected: (_) {
                    ref.read(tutorFilterProvider.notifier).setType(null);
                  },
                ),
                FilterChip(
                  label: const Text('School subjects'),
                  selected: filter.selectedType == SubjectType.schoolSubject,
                  onSelected: (selected) {
                    ref
                        .read(tutorFilterProvider.notifier)
                        .setType(selected ? SubjectType.schoolSubject : null);
                  },
                ),
                FilterChip(
                  label: const Text('Skills'),
                  selected: filter.selectedType == SubjectType.skill,
                  onSelected: (selected) {
                    ref
                        .read(tutorFilterProvider.notifier)
                        .setType(selected ? SubjectType.skill : null);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            const SubjectFilterBar(),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Available tutors',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${tutors.length} found',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (filter.hasFilters)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    ref.read(tutorFilterProvider.notifier).clear();
                  },
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Clear filters'),
                ),
              ),

            if (tutorsAsync.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (tutorsAsync.hasError)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.error_outline, size: 40, color: colors.error),
                    const SizedBox(height: 8),
                    const Text('Could not load tutors.'),
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      onPressed: () => ref.invalidate(tutorsProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else if (tutors.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 40,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No tutors found.',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try changing your search or filters.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final tutor in tutors)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Text(initialsOf(tutor.name)),
                    ),
                    title: Text(tutor.name, style: theme.textTheme.titleMedium),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tutor.fieldOfStudy),
                          Text(
                            tutor.school,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star, size: 16, color: starColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${tutor.ratingAverage.toStringAsFixed(1)} '
                                    '(${tutor.ratingCount})',
                                  ),
                                ],
                              ),
                              Text(
                                'ETB ${tutor.pricePerHour.toStringAsFixed(0)} / hr',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.push('/tutors/${tutor.userId}');
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
