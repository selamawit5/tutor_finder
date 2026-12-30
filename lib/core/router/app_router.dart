import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/theme/responsive_body.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/auth/presentation/sign_in_screen.dart';
import 'package:tutor_finder/features/bookings/presentation/book_session_screen.dart';
import 'package:tutor_finder/features/bookings/presentation/my_bookings_screen.dart';
import 'package:tutor_finder/features/reviews/presentation/leave_review_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/edit_tutor_profile_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/find_tutors_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/tutor_profile_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/auth',
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final isAuthRoute = state.matchedLocation == '/auth';

      return authState.when(
        loading: () => null,
        error: (error, stackTrace) => isAuthRoute ? null : '/auth',
        data: (user) {
          if (user == null) {
            return isAuthRoute ? null : '/auth';
          }
          return isAuthRoute ? '/tutors' : null;
        },
      );
    },
    routes: [
      GoRoute(path: '/auth', builder: (_, _) => const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) {
          return _AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tutors',
                builder: (_, _) => const FindTutorsScreen(),
                routes: [
                  GoRoute(
                    path: ':tutorId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, state) => TutorProfileScreen(
                      tutorId: state.pathParameters['tutorId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'book',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, state) => BookSessionScreen(
                          tutorId: state.pathParameters['tutorId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, state) => EditTutorProfileScreen(
                          tutorId: state.pathParameters['tutorId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (_, _) => const MyBookingsScreen(),
                routes: [
                  GoRoute(
                    path: ':bookingId/review',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, state) => LeaveReviewScreen(
                      bookingId: state.pathParameters['bookingId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile/edit',
                builder: (_, _) {
                  return Consumer(
                    builder: (_, ref, _) {
                      final user = ref.watch(authProvider);
                      if (user != null && user.role == UserRole.tutor) {
                        return EditTutorProfileScreen(tutorId: user.id);
                      }
                      return AccountOverviewScreen(user: user);
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.listen(authStateProvider, (previous, next) {
    router.refresh();
  });

  ref.onDispose(router.dispose);
  return router;
});

class AccountOverviewScreen extends ConsumerWidget {
  const AccountOverviewScreen({required this.user, super.key});

  final AppUser? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = user;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: currentUser == null
          ? const Center(child: Text('Please sign in to view your profile.'))
          : ResponsiveBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: colors.primaryContainer,
                            foregroundColor: colors.onPrimaryContainer,
                            child: const Icon(Icons.person_outline),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentUser.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentUser.email,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Chip(
                                  label: Text(
                                    currentUser.role.name.toUpperCase(),
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tutor profile editing is available for tutor accounts.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(authProvider.notifier).signOut();
                      if (context.mounted) {
                        context.go('/auth');
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search),
                  label: Text('Find Tutors'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: Text('My Bookings'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Find Tutors',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'My Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
