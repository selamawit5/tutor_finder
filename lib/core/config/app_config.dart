import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum AppFlavor { development, production }

class AppConfig {
  static AppFlavor get flavor {
    const defined = String.fromEnvironment('APP_FLAVOR');
    final raw = defined.isNotEmpty ? defined : (appFlavor ?? '');
    if (raw == 'development') {
      return AppFlavor.development;
    }
    return AppFlavor.production;
  }

  static bool get isDevelopment => flavor == AppFlavor.development;

  static bool get useFirebaseEmulators {
    const override = String.fromEnvironment('USE_FIREBASE_EMULATORS');
    if (override == 'true') return true;
    if (override == 'false') return false;
    return isDevelopment;
  }

  static String get firebaseEmulatorHost {
    const configuredHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
    if (configuredHost.isNotEmpty) return configuredHost;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return '10.0.2.2';
    }
    return '127.0.0.1';
  }

  /// Base URL for the Dart Shelf REST & Option B AI backend (`backend/`).
  /// Pass `--dart-define=REST_BASE_URL=https://...` (or `PROD_REST_BASE_URL` /
  /// `DEV_REST_BASE_URL`) to point to a deployed or LAN Dart Shelf server.
  static String get restBaseUrl {
    const sharedOverride = String.fromEnvironment('REST_BASE_URL');
    if (sharedOverride.isNotEmpty) return sharedOverride;

    if (isDevelopment) {
      const devOverride = String.fromEnvironment('DEV_REST_BASE_URL');
      return devOverride.isNotEmpty ? devOverride : 'http://10.0.2.2:8080';
    }

    const prodOverride = String.fromEnvironment('PROD_REST_BASE_URL');
    return prodOverride.isNotEmpty ? prodOverride : 'http://10.0.2.2:8080';
  }
}
