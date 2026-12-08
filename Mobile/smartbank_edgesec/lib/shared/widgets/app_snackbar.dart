import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

enum SnackbarType { success, error, warning, info }

/// SnackBar thématique respectant la palette de 6 couleurs
abstract class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    SnackbarType type = SnackbarType.info,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final (color, icon) = switch (type) {
      SnackbarType.success => (AppColors.green, Icons.check_circle_outline),
      SnackbarType.error => (AppColors.red, Icons.error_outline),
      SnackbarType.warning => (AppColors.red, Icons.warning_amber_outlined),
      SnackbarType.info => (AppColors.blue, Icons.info_outline),
    };

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.black,
        content: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: AppColors.green,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }
}
