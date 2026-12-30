import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/features/auth/data/in_memory_auth_repository.dart';
import 'package:tutor_finder/features/auth/data/profile_photo_service.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return InMemoryAuthRepository();
});

/// Takes and uploads profile photos. Replaced with a fake in tests.
final profilePhotoServiceProvider = Provider<ProfilePhotoService>(
  (ref) => ProfilePhotoService(),
);

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

class AuthNotifier extends Notifier<AppUser?> {
  late AuthRepository _repository;

  @override
  AppUser? build() {
    _repository = ref.watch(authRepositoryProvider);

    final initialUser = _repository.getCurrentUser();

    final subscription = _repository.watchAuthState().listen(
      (user) {
        if (ref.mounted) {
          state = user;
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        // Keep the current authentication state if the stream reports an error.
      },
    );

    ref.onDispose(() {
      subscription.cancel();
    });

    return initialUser;
  }

  Future<void> signIn({
    required String email,
    String password = '',
    required UserRole role,
  }) async {
    state = await _repository.signIn(
      email: email,
      password: password,
      role: role,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    String password = '',
    required UserRole role,
  }) async {
    state = await _repository.signUp(
      name: name,
      email: email,
      password: password,
      role: role,
    );
  }

  Future<void> switchDemoUser(AppUser user) async {
    state = await _repository.signIn(email: user.email, role: user.role);
  }

  Future<void> updatePhotoUrl(String photoUrl) async {
    state = await _repository.updatePhotoUrl(photoUrl);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = null;
  }
}

class SignInFormState {
  const SignInFormState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.role = UserRole.student,
    this.isSignUp = false,
    this.isSubmitting = false,
  });

  final String name;
  final String email;
  final String password;
  final UserRole role;
  final bool isSignUp;
  final bool isSubmitting;

  SignInFormState copyWith({
    String? name,
    String? email,
    String? password,
    UserRole? role,
    bool? isSignUp,
    bool? isSubmitting,
  }) {
    return SignInFormState(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      isSignUp: isSignUp ?? this.isSignUp,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

final signInFormProvider =
    NotifierProvider<SignInFormNotifier, SignInFormState>(
      SignInFormNotifier.new,
    );

class SignInFormNotifier extends Notifier<SignInFormState> {
  @override
  SignInFormState build() => const SignInFormState();

  void setName(String value) {
    state = state.copyWith(name: value);
  }

  void setEmail(String value) {
    state = state.copyWith(email: value);
  }

  void setPassword(String value) {
    state = state.copyWith(password: value);
  }

  void setRole(UserRole value) {
    state = state.copyWith(role: value);
  }

  void toggleMode() {
    state = state.copyWith(isSignUp: !state.isSignUp);
  }

  void setSubmitting(bool value) {
    state = state.copyWith(isSubmitting: value);
  }
}

// Indicates whether the application is using Firebase repositories.
final isFirebaseModeProvider = Provider<bool>((ref) => false);

// Tracks the asynchronous authentication session independently of authProvider.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.watchAuthState();
});

// Holds authentication and validation errors for inline display.
final authErrorProvider = NotifierProvider<AuthErrorNotifier, String?>(
  AuthErrorNotifier.new,
);

class AuthErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void show(String message) => state = message;

  void clear() => state = null;
}
