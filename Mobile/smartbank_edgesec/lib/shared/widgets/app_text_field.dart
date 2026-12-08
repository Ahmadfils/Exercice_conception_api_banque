import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/theme/app_colors.dart';

/// Champ de saisie réutilisable aligné sur le thème SmartBank
class AppTextField extends StatelessWidget {
  final String? id;
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool enabled;
  final void Function(String)? onFieldSubmitted;
  final int? maxLines;
  final int maxLength;
  final TextInputAction? textInputAction;

  const AppTextField({
    this.id,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.enabled = true,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.maxLength = 100,
    this.textInputAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: Key(id ?? label),
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      enabled: enabled,
      maxLines: maxLines,
      textInputAction: textInputAction ?? TextInputAction.next,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.grey)
            : null,
        suffixIcon: suffixIcon,
        counterText: '', // Masquer le compteur de caractères
      ),
    );
  }
}

/// Champ montant (BIF) avec formatage
class AmountTextField extends StatelessWidget {
  final String id;
  final TextEditingController controller;
  final String? label;
  final bool enabled;
  final String? Function(String?)? validator;

  const AmountTextField({
    required this.id,
    required this.controller,
    this.label,
    this.enabled = true,
    this.validator,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      id: id,
      controller: controller,
      label: label ?? 'Montant (BIF)',
      hint: 'Ex: 50000',
      prefixIcon: Icons.monetization_on_outlined,
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      enabled: enabled,
      validator: validator ??
          (v) {
            if (v == null || v.trim().isEmpty) return 'Montant requis';
            final val = double.tryParse(v.trim());
            if (val == null || val <= 0) return 'Montant invalide';
            return null;
          },
    );
  }
}
