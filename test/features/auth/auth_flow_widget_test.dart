import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/router/app_router.dart';
import 'package:tutor_finder/features/auth/data/in_memory_auth_repository.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';

void main() {
  testWidgets('authentication screen supports direct tutor registration', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWith(
            (ref) => InMemoryAuthRepository(),
          ),
          authStateProvider.overrideWith((ref) => Stream.value(null)),
          isFirebaseModeProvider.overrideWith((ref) => false),
        ],
        child: Consumer(
          builder: (context, ref, child) {
            final router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Select your role'), findsOneWidget);

    await tester.tap(find.text('New to Tutor Finder? Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);

    final tutorChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Tutor'),
    );
    expect(tutorChip.selected, isFalse);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Tutor'));
    await tester.pumpAndSettle();

    final selectedTutorChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Tutor'),
    );
    expect(selectedTutorChip.selected, isTrue);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
