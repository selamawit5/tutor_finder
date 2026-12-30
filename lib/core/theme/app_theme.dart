import 'package:flutter/material.dart';

@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.pendingContainer,
    required this.onPendingContainer,
    required this.acceptedContainer,
    required this.onAcceptedContainer,
    required this.completedContainer,
    required this.onCompletedContainer,
    required this.declinedContainer,
    required this.onDeclinedContainer,
    required this.ratingStar,
  });

  final Color pendingContainer;
  final Color onPendingContainer;
  final Color acceptedContainer;
  final Color onAcceptedContainer;
  final Color completedContainer;
  final Color onCompletedContainer;
  final Color declinedContainer;
  final Color onDeclinedContainer;
  final Color ratingStar;

  static const light = AppStatusColors(
    pendingContainer: Color(0xFFFEF3C7),
    onPendingContainer: Color(0xFF78350F),
    acceptedContainer: Color(0xFFDBEAFE),
    onAcceptedContainer: Color(0xFF1E3A8A),
    completedContainer: Color(0xFFDCFCE7),
    onCompletedContainer: Color(0xFF14532D),
    declinedContainer: Color(0xFFFEE2E2),
    onDeclinedContainer: Color(0xFF7F1D1D),
    ratingStar: Color(0xFFD97706),
  );

  static const dark = AppStatusColors(
    pendingContainer: Color(0xFF451A03),
    onPendingContainer: Color(0xFFFDE68A),
    acceptedContainer: Color(0xFF1E3A8A),
    onAcceptedContainer: Color(0xFFBFDBFE),
    completedContainer: Color(0xFF14532D),
    onCompletedContainer: Color(0xFFBBF7D0),
    declinedContainer: Color(0xFF7F1D1D),
    onDeclinedContainer: Color(0xFFFECACA),
    ratingStar: Color(0xFFFBBF24),
  );

  @override
  AppStatusColors copyWith({
    Color? pendingContainer,
    Color? onPendingContainer,
    Color? acceptedContainer,
    Color? onAcceptedContainer,
    Color? completedContainer,
    Color? onCompletedContainer,
    Color? declinedContainer,
    Color? onDeclinedContainer,
    Color? ratingStar,
  }) {
    return AppStatusColors(
      pendingContainer: pendingContainer ?? this.pendingContainer,
      onPendingContainer: onPendingContainer ?? this.onPendingContainer,
      acceptedContainer: acceptedContainer ?? this.acceptedContainer,
      onAcceptedContainer: onAcceptedContainer ?? this.onAcceptedContainer,
      completedContainer: completedContainer ?? this.completedContainer,
      onCompletedContainer: onCompletedContainer ?? this.onCompletedContainer,
      declinedContainer: declinedContainer ?? this.declinedContainer,
      onDeclinedContainer: onDeclinedContainer ?? this.onDeclinedContainer,
      ratingStar: ratingStar ?? this.ratingStar,
    );
  }

  @override
  AppStatusColors lerp(ThemeExtension<AppStatusColors>? other, double t) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(
      pendingContainer: Color.lerp(
        pendingContainer,
        other.pendingContainer,
        t,
      )!,
      onPendingContainer: Color.lerp(
        onPendingContainer,
        other.onPendingContainer,
        t,
      )!,
      acceptedContainer: Color.lerp(
        acceptedContainer,
        other.acceptedContainer,
        t,
      )!,
      onAcceptedContainer: Color.lerp(
        onAcceptedContainer,
        other.onAcceptedContainer,
        t,
      )!,
      completedContainer: Color.lerp(
        completedContainer,
        other.completedContainer,
        t,
      )!,
      onCompletedContainer: Color.lerp(
        onCompletedContainer,
        other.onCompletedContainer,
        t,
      )!,
      declinedContainer: Color.lerp(
        declinedContainer,
        other.declinedContainer,
        t,
      )!,
      onDeclinedContainer: Color.lerp(
        onDeclinedContainer,
        other.onDeclinedContainer,
        t,
      )!,
      ratingStar: Color.lerp(ratingStar, other.ratingStar, t)!,
    );
  }
}

class AppTheme {
  static const Color _seedColor = Color(0xFF284B8C);

  static ThemeData get lightTheme => _buildTheme(
    ColorScheme.fromSeed(seedColor: _seedColor, brightness: Brightness.light),
    AppStatusColors.light,
  );

  static ThemeData get darkTheme => _buildTheme(
    ColorScheme.fromSeed(seedColor: _seedColor, brightness: Brightness.dark),
    AppStatusColors.dark,
  );

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    AppStatusColors statusColors,
  ) {
    final isLight = colorScheme.brightness == Brightness.light;
    final baseTextTheme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
    ).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: [statusColors],
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: baseTextTheme.copyWith(
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight
            ? colorScheme.surfaceContainerLowest
            : colorScheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.secondaryContainer,
        labelType: NavigationRailLabelType.all,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
  }
}
