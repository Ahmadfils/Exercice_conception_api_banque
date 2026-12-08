import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';

/// Bouton principal réutilisable avec état de chargement
/// et protection contre les doubles soumissions.
class AppButton extends StatefulWidget {
  final String? id;
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? width;
  final ButtonStyle? style;

  const AppButton({
    this.id,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.width,
    this.style,
    super.key,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: 52,
      child: ElevatedButton(
        key: Key(widget.id ?? widget.label),
        onPressed: isDisabled
            ? null
            : () {
                if (_isPressed) return; // Protection double-clic
                setState(() => _isPressed = true);
                widget.onPressed?.call();
                // Réactiver après 2 secondes pour éviter les doubles soumissions
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) setState(() => _isPressed = false);
                });
              },
        style: widget.style ??
            ElevatedButton.styleFrom(
              backgroundColor:
                  widget.backgroundColor ?? AppColors.green,
              foregroundColor:
                  widget.foregroundColor ?? AppColors.white,
              disabledBackgroundColor: AppColors.grey,
              disabledForegroundColor: AppColors.white,
            ),
        child: widget.isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(widget.label),
                ],
              ),
      ),
    );
  }
}

/// Bouton secondaire (contour vert)
class AppOutlinedButton extends StatelessWidget {
  final String id;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? foregroundColor;

  const AppOutlinedButton({
    required this.id,
    required this.label,
    this.onPressed,
    this.icon,
    this.foregroundColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        key: Key(id),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
