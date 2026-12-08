import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../domain/pin_provider.dart';

class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _clearControllers();
    _oldPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  void _clearControllers() {
    _oldPinController.clear();
    _newPinController.clear();
    _confirmPinController.clear();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final oldPin = _oldPinController.text.trim();
    final newPin = _newPinController.text.trim();

    // Effacement immédiat de la saisie en mémoire (DevSecOps)
    _clearControllers();

    await ref.read(pinChangeProvider.notifier).changePin(
          ancienPin: oldPin,
          nouveauPin: newPin,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pinChangeProvider);

    ref.listen<PinChangeState>(pinChangeProvider, (_, next) {
      if (next.isSuccess) {
        AppSnackbar.show(
          context,
          message:
              'Code PIN modifié avec succès. Veuillez vous reconnecter avec votre nouveau code.',
          type: SnackbarType.success,
        );
        ref.read(pinChangeProvider.notifier).reset();
        context.go('/login');
      } else if (next.hasError) {
        AppSnackbar.show(
          context,
          message: next.errorMessage ?? 'Erreur lors du changement de PIN.',
          type: SnackbarType.error,
        );
        ref.read(pinChangeProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le code PIN'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avertissement de sécurité
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.blue),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.security, color: AppColors.blue, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pour votre sécurité, votre code PIN doit comporter 4 à 6 chiffres. '
                        'Après validation, votre session sera révoquée et vous devrez vous reconnecter.',
                        style: TextStyle(fontSize: 13, color: AppColors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Ancien PIN
              TextFormField(
                controller: _oldPinController,
                obscureText: _obscureOld,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  labelText: 'Code PIN actuel',
                  prefixIcon: const Icon(Icons.lock_outline, color: AppColors.grey),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureOld ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.grey,
                    ),
                    onPressed: () => setState(() => _obscureOld = !_obscureOld),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Veuillez saisir votre code PIN actuel';
                  }
                  if (val.length < 4 || val.length > 6) {
                    return 'Le PIN doit comporter entre 4 et 6 chiffres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nouveau PIN
              TextFormField(
                controller: _newPinController,
                obscureText: _obscureNew,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  labelText: 'Nouveau code PIN (4 à 6 chiffres)',
                  prefixIcon: const Icon(Icons.vpn_key_outlined, color: AppColors.grey),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.grey,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Veuillez saisir votre nouveau code PIN';
                  }
                  if (val.length < 4 || val.length > 6) {
                    return 'Le code PIN doit comporter entre 4 et 6 chiffres';
                  }
                  if (val == _oldPinController.text) {
                    return 'Le nouveau code doit être différent de l\'ancien';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Confirmation
              TextFormField(
                controller: _confirmPinController,
                obscureText: _obscureConfirm,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  labelText: 'Confirmer le nouveau code PIN',
                  prefixIcon: const Icon(Icons.check_circle_outline, color: AppColors.grey),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.grey,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                validator: (val) {
                  if (val != _newPinController.text) {
                    return 'Les deux codes ne correspondent pas';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Bouton de validation
              AppButton(
                label: 'Modifier le code PIN',
                icon: Icons.check,
                isLoading: state.isLoading,
                onPressed: state.isLoading ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
