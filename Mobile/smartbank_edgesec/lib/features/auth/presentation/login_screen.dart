import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/errors/api_exception.dart';
import '../domain/client_session_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_snackbar.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _compteIdController = TextEditingController();
  final _pinController = TextEditingController();

  bool _pinVisible = false;
  bool _submitted = false;

  late AnimationController _logoController;
  late Animation<double> _logoAnimation;
  late AnimationController _formController;
  late Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoAnimation = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutBack,
    );
    _formController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOutCubic,
    ));

    Future.delayed(const Duration(milliseconds: 200), () {
      _logoController.forward();
      Future.delayed(const Duration(milliseconds: 300), () {
        _formController.forward();
      });
    });
  }

  @override
  void dispose() {
    _compteIdController.dispose();
    _pinController.dispose();
    _logoController.dispose();
    _formController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(clientSessionProvider);
    final theme = Theme.of(context);
    final isLoading = sessionState.valueOrNull?.isLoading ?? false;

    // Écouter les changements d'état
    ref.listen<AsyncValue<ClientSessionState>>(
      clientSessionProvider,
      (_, next) {
        final val = next.valueOrNull;
        if (val == null) return;

        if (val.isAuthenticated) {
          context.go('/dashboard');
          return;
        }

        if (val.hasError && _submitted) {
          _submitted = false;
          if (val.isLocked) {
            AppSnackbar.show(
              context,
              message: val.errorMessage!,
              type: SnackbarType.warning,
            );
          } else if (val.isFraudBlocked) {
            AppSnackbar.show(
              context,
              message: val.errorMessage!,
              type: SnackbarType.error,
            );
          } else {
            AppSnackbar.show(
              context,
              message: val.errorMessage!,
              type: SnackbarType.error,
            );
          }
        }
      },
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 48),

              // ─── Logo animé ──────────────────────────────────
              ScaleTransition(
                scale: _logoAnimation,
                child: _buildLogoSection(theme),
              ),

              const SizedBox(height: 48),

              // ─── Formulaire animé ────────────────────────────
              SlideTransition(
                position: _formSlide,
                child: FadeTransition(
                  opacity: _formController,
                  child: _buildForm(theme, isLoading),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.green.withValues(alpha: 0.3),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance,
            size: 44,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'SmartBank EdgeSec',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: AppColors.green,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Accédez à votre compte en toute sécurité',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildForm(ThemeData theme, bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Numéro de compte ────────────────────────────────
          AppTextField(
            id: 'login_compte_id',
            controller: _compteIdController,
            label: 'Numéro de compte',
            hint: 'Ex: CHQ-1100',
            prefixIcon: Icons.credit_card_outlined,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
              _UpperCaseTextFormatter(),
            ],
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Numéro de compte requis';
              }
              return null;
            },
            enabled: !isLoading,
          ),

          const SizedBox(height: 16),

          // ─── PIN ─────────────────────────────────────────────
          AppTextField(
            id: 'login_pin',
            controller: _pinController,
            label: 'Code PIN',
            hint: '4 à 6 chiffres',
            prefixIcon: Icons.lock_outline,
            obscureText: !_pinVisible,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            suffixIcon: IconButton(
              icon: Icon(
                _pinVisible ? Icons.visibility_off : Icons.visibility,
                color: AppColors.grey,
              ),
              onPressed: () => setState(() => _pinVisible = !_pinVisible),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Code PIN requis';
              }
              if (v.trim().length < 4) {
                return 'Le PIN doit comporter 4 à 6 chiffres';
              }
              return null;
            },
            enabled: !isLoading,
            onFieldSubmitted: (_) => _submit(),
          ),

          const SizedBox(height: 8),

          // ─── Message de sécurité ─────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.blueBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.security,
                  color: AppColors.blue,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ─── Bouton de connexion ─────────────────────────────
          AppButton(
            id: 'login_submit_btn',
            label: 'Se connecter',
            onPressed: isLoading ? null : _submit,
            isLoading: isLoading,
            icon: Icons.login,
          ),

          const SizedBox(height: 16),

          // ─── Alerte compte verrouillé ────────────────────────
          _buildLockInfo(theme),
        ],
      ),
    );
  }

  Widget _buildLockInfo(ThemeData theme) {
    final val = ref.watch(clientSessionProvider).valueOrNull;
    if (val == null || !val.isLocked) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.redBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock, color: AppColors.red, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Compte temporairement verrouillé.\nRéessayez dans 15 minutes.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _submitted = true;

    final compteId = _compteIdController.text.trim();
    final pin = _pinController.text.trim();

    // Effacer le PIN du controller immédiatement après lecture
    Future.microtask(() => _pinController.clear());

    await ref
        .read(clientSessionProvider.notifier)
        .login(compteId: compteId, pin: pin);
  }
}

/// Transforme automatiquement le texte en majuscules (pour l'ID de compte)
class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
