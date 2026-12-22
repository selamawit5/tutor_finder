import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/app.dart';
import 'package:tutor_finder/features/auth/data/in_memory_auth_repository.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';

void main() {
  testWidgets('TutorFinderApp renders sign in screen initially', (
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
        child: const TutorFinderApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Tutor Finder'), findsOneWidget);
    expect(find.text('Select your role'), findsOneWidget);
  });
}
