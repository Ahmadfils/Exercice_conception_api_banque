import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartbank_edgesec/app/theme/app_colors.dart';
import 'package:smartbank_edgesec/app/theme/app_theme.dart';

void main() {
  group('Règle stricte des 6 couleurs (DevSecOps Design System)', () {
    test('Les 6 couleurs fondamentales correspondent exactement au cahier des charges', () {
      // 1. Blanc #FFFFFF
      expect(AppColors.white.value, equals(0xFFFFFFFF));

      // 2. Vert #008000
      expect(AppColors.green.value, equals(0xFF008000));

      // 3. Rouge #FF0000
      expect(AppColors.red.value, equals(0xFFFF0000));

      // 4. Noir #000000
      expect(AppColors.black.value, equals(0xFF000000));

      // 5. Bleu #0000FF
      expect(AppColors.blue.value, equals(0xFF0000FF));

      // 6. Gris #808080
      expect(AppColors.grey.value, equals(0xFF808080));
    });

    test('Les thèmes clair et sombre s\'instancient correctement', () {
      final lightTheme = AppTheme.light;
      final darkTheme = AppTheme.dark;

      expect(lightTheme.brightness, equals(Brightness.light));
      expect(darkTheme.brightness, equals(Brightness.dark));

      // Vérifie les couleurs primaires
      expect(lightTheme.colorScheme.primary, equals(AppColors.green));
      expect(lightTheme.colorScheme.secondary, equals(AppColors.blue));
      expect(lightTheme.colorScheme.error, equals(AppColors.red));

      expect(darkTheme.colorScheme.primary, equals(AppColors.green));
      expect(darkTheme.colorScheme.secondary, equals(AppColors.blue));
      expect(darkTheme.colorScheme.error, equals(AppColors.red));
    });
  });
}
