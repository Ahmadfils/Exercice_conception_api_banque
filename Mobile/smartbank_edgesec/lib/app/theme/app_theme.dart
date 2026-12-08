import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Thèmes Material 3 configurés explicitement pour respecter
/// la palette de 6 couleurs autorisées.
abstract final class AppTheme {
  // ─── Typographie partagée ───────────────────────────────────────
  static const String _fontFamily = 'Inter';

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 57,
        fontWeight: FontWeight.w400,
        color: primary,
        letterSpacing: -0.25,
      ),
      displayMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 45,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      displaySmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 36,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      headlineLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: 0.15,
      ),
      titleSmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: 0.1,
      ),
      bodyLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: primary,
        letterSpacing: 0.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primary,
        letterSpacing: 0.25,
      ),
      bodySmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondary,
        letterSpacing: 0.4,
      ),
      labelLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primary,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: 0.5,
      ),
      labelSmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: secondary,
        letterSpacing: 0.5,
      ),
    );
  }

  // ─── Schéma de couleurs clair ───────────────────────────────────
  static final ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.green,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.greenBackground,
    onPrimaryContainer: AppColors.green,
    secondary: AppColors.blue,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.blueBackground,
    onSecondaryContainer: AppColors.blue,
    tertiary: AppColors.grey,
    onTertiary: AppColors.white,
    tertiaryContainer: AppColors.greyLight,
    onTertiaryContainer: AppColors.black,
    error: AppColors.red,
    onError: AppColors.white,
    errorContainer: AppColors.redBackground,
    onErrorContainer: AppColors.red,
    surface: AppColors.white,
    onSurface: AppColors.blackText,
    surfaceContainerHighest: AppColors.greyLight,
    onSurfaceVariant: AppColors.grey,
    outline: AppColors.grey,
    outlineVariant: AppColors.greyLight,
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.black,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.green,
  );

  // ─── Schéma de couleurs sombre ──────────────────────────────────
  static final ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.green,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.greenDark,
    onPrimaryContainer: AppColors.white,
    secondary: AppColors.blue,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.blueBackground,
    onSecondaryContainer: AppColors.white,
    tertiary: AppColors.grey,
    onTertiary: AppColors.black,
    tertiaryContainer: AppColors.darkDivider,
    onTertiaryContainer: AppColors.white,
    error: AppColors.red,
    onError: AppColors.white,
    errorContainer: AppColors.redBackground,
    onErrorContainer: AppColors.red,
    surface: AppColors.darkSurface,
    onSurface: AppColors.white,
    surfaceContainerHighest: AppColors.darkCard,
    onSurfaceVariant: AppColors.whiteMuted,
    outline: AppColors.grey,
    outlineVariant: AppColors.darkDivider,
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.white,
    onInverseSurface: AppColors.black,
    inversePrimary: AppColors.greenDark,
  );

  // ─── Thème clair ────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: _fontFamily,
        colorScheme: _lightColorScheme,
        textTheme: _buildTextTheme(AppColors.blackText, AppColors.grey),
        scaffoldBackgroundColor: AppColors.white,

        // AppBar
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.black,
          elevation: 0,
          shadowColor: AppColors.greyLight,
          surfaceTintColor: AppColors.white,
          titleTextStyle: TextStyle(
            fontFamily: _fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
          iconTheme: const IconThemeData(color: AppColors.black),
          actionsIconTheme: const IconThemeData(color: AppColors.black),
        ),

        // Boutons primaires (vert)
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: AppColors.grey,
            disabledForegroundColor: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Boutons contour (vert)
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.green,
            side: const BorderSide(color: AppColors.green, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Boutons texte (bleu)
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.blue,
            textStyle: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // Champs de saisie
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.greyLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.grey, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.green, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.red, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.red, width: 2),
          ),
          labelStyle: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.grey,
          ),
          hintStyle: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.grey,
          ),
          errorStyle: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.red,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),

        // Cartes
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 2,
          shadowColor: AppColors.greyLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.greyLight, width: 1),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        ),

        // Navigation inférieure
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.greenBackground,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.green);
            }
            return const IconThemeData(color: AppColors.grey);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontFamily: _fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.green,
              );
            }
            return const TextStyle(
              fontFamily: _fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.grey,
            );
          }),
          elevation: 8,
          shadowColor: AppColors.greyLight,
          surfaceTintColor: AppColors.white,
        ),

        // Divider
        dividerTheme: const DividerThemeData(
          color: AppColors.greyLight,
          thickness: 1,
        ),

        // Chips
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.greyLight,
          selectedColor: AppColors.greenBackground,
          labelStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 12,
            color: AppColors.black,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),

        // SnackBar
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.black,
          contentTextStyle: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.white,
            fontSize: 14,
          ),
          actionTextColor: AppColors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          behavior: SnackBarBehavior.floating,
        ),

        // Dialog
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),

        // Switch
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.green;
            return AppColors.grey;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.greenBackground;
            }
            return AppColors.greyLight;
          }),
        ),

        // CheckBox
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.green;
            return AppColors.white;
          }),
          checkColor: WidgetStateProperty.all(AppColors.white),
          side: const BorderSide(color: AppColors.grey, width: 1.5),
        ),

        // CircularProgressIndicator
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.green,
          linearTrackColor: AppColors.greyLight,
        ),

        // FloatingActionButton
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.white,
          elevation: 4,
        ),

        // ListTile
        listTileTheme: const ListTileThemeData(
          iconColor: AppColors.grey,
          textColor: AppColors.blackText,
        ),

        // Badge
        badgeTheme: const BadgeThemeData(
          backgroundColor: AppColors.red,
          textColor: AppColors.white,
        ),
      );

  // ─── Thème sombre ────────────────────────────────────────────────
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        fontFamily: _fontFamily,
        colorScheme: _darkColorScheme,
        textTheme:
            _buildTextTheme(AppColors.white, AppColors.whiteMuted),
        scaffoldBackgroundColor: AppColors.darkSurface,

        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.darkCard,
          foregroundColor: AppColors.white,
          elevation: 0,
          shadowColor: AppColors.black,
          surfaceTintColor: AppColors.darkCard,
          titleTextStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
          iconTheme: const IconThemeData(color: AppColors.white),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: AppColors.grey,
            disabledForegroundColor: AppColors.whiteMuted,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
              fontFamily: _fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.green,
            side: const BorderSide(color: AppColors.green, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.blue,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.darkDivider, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.green, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.red, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.red, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.whiteMuted),
          hintStyle: const TextStyle(color: AppColors.whiteMuted),
          errorStyle: const TextStyle(color: AppColors.red),
        ),

        cardTheme: CardThemeData(
          color: AppColors.darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.darkDivider, width: 1),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6),
        ),

        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.darkCard,
          indicatorColor: AppColors.greenDark,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.white);
            }
            return const IconThemeData(color: AppColors.grey);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontFamily: _fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.green,
              );
            }
            return const TextStyle(
              fontFamily: _fontFamily,
              fontSize: 12,
              color: AppColors.grey,
            );
          }),
          elevation: 8,
        ),

        dividerTheme: const DividerThemeData(
          color: AppColors.darkDivider,
          thickness: 1,
        ),

        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.darkCard,
          contentTextStyle: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.white,
            fontSize: 14,
          ),
          actionTextColor: AppColors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          behavior: SnackBarBehavior.floating,
        ),

        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.darkCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),

        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.green,
          linearTrackColor: AppColors.darkDivider,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.white,
        ),

        listTileTheme: const ListTileThemeData(
          iconColor: AppColors.grey,
          textColor: AppColors.white,
        ),

        badgeTheme: const BadgeThemeData(
          backgroundColor: AppColors.red,
          textColor: AppColors.white,
        ),
      );
}
