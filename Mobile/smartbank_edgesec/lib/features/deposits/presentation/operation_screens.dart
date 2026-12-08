import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/models/bank_models.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../domain/operation_providers.dart';
import '../../accounts/domain/account_provider.dart';
import 'operation_result_screen.dart';

// ─── Écran Dépôt ─────────────────────────────────────────────

class DepositScreen extends ConsumerStatefulWidget {
  const DepositScreen({super.key});

  @override
  ConsumerState<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends ConsumerState<DepositScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  bool _confirmVisible = false;

  @override
  void dispose() {
    _montantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(depositProvider);
    final accountState = ref.watch(accountProvider).valueOrNull;

    ref.listen<OperationState>(depositProvider, (_, next) {
      if (next.isSuccess) {
        ref.read(accountProvider.notifier).refreshAccount();
        context.push('/operation-result', extra: next.result);
      } else if (next.hasError) {
        AppSnackbar.show(
          context,
          message: next.errorMessage!,
          type: next.isFraudBlocked
              ? SnackbarType.warning
              : SnackbarType.error,
        );
        ref.read(depositProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Dépôt')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SoldeInfo(account: accountState?.account),
              const SizedBox(height: 24),
              const _OperationIcon(
                icon: Icons.add_circle_outline,
                color: AppColors.green,
                label: 'Dépôt en compte',
              ),
              const SizedBox(height: 24),
              AmountTextField(
                id: 'deposit_amount',
                controller: _montantController,
                enabled: !state.isLoading,
              ),
              const SizedBox(height: 8),
              Text(
                'Le compte crédité est déduit automatiquement de votre session.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey,
                    ),
              ),
              const SizedBox(height: 32),
              AppButton(
                id: 'deposit_confirm_btn',
                label: 'Confirmer le dépôt',
                isLoading: state.isLoading,
                onPressed: state.isLoading ? null : _showConfirmation,
                icon: Icons.add_circle_outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfirmation() {
    if (!_formKey.currentState!.validate()) return;
    final montant = double.parse(_montantController.text.trim());

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ConfirmationSheet(
        title: 'Confirmer le dépôt',
        details: [
          _ConfirmDetail(label: 'Type', value: 'Dépôt'),
          _ConfirmDetail(
            label: 'Montant',
            value: FormatUtils.formatBif(montant),
          ),
        ],
        onConfirm: () {
          Navigator.pop(context);
          ref.read(depositProvider.notifier).deposit(montant);
        },
      ),
    );
  }
}

// ─── Écran Retrait ────────────────────────────────────────────

class WithdrawScreen extends ConsumerStatefulWidget {
  const WithdrawScreen({super.key});

  @override
  ConsumerState<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends ConsumerState<WithdrawScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();

  @override
  void dispose() {
    _montantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(withdrawProvider);
    final accountState = ref.watch(accountProvider).valueOrNull;

    ref.listen<OperationState>(withdrawProvider, (_, next) {
      if (next.isSuccess) {
        ref.read(accountProvider.notifier).refreshAccount();
        context.push('/operation-result', extra: next.result);
      } else if (next.hasError) {
        AppSnackbar.show(
          context,
          message: next.errorMessage!,
          type: next.isFraudBlocked
              ? SnackbarType.warning
              : SnackbarType.error,
        );
        ref.read(withdrawProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Retrait')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SoldeInfo(account: accountState?.account),
              const SizedBox(height: 24),
              const _OperationIcon(
                icon: Icons.remove_circle_outline,
                color: AppColors.red,
                label: 'Retrait de compte',
              ),
              const SizedBox(height: 24),
              AmountTextField(
                id: 'withdraw_amount',
                controller: _montantController,
                enabled: !state.isLoading,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Montant requis';
                  final val = double.tryParse(v);
                  if (val == null || val <= 0) return 'Montant invalide';
                  final available =
                      accountState?.account?.soldeDisponible ?? 0;
                  if (val > available) {
                    return 'Solde disponible insuffisant (${FormatUtils.formatBif(available)})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              AppButton(
                id: 'withdraw_confirm_btn',
                label: 'Confirmer le retrait',
                isLoading: state.isLoading,
                onPressed: state.isLoading ? null : _showConfirmation,
                icon: Icons.remove_circle_outline,
                backgroundColor: AppColors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfirmation() {
    if (!_formKey.currentState!.validate()) return;
    final montant = double.parse(_montantController.text.trim());

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ConfirmationSheet(
        title: 'Confirmer le retrait',
        isDebit: true,
        details: [
          _ConfirmDetail(label: 'Type', value: 'Retrait'),
          _ConfirmDetail(
            label: 'Montant',
            value: FormatUtils.formatBif(montant),
          ),
        ],
        onConfirm: () {
          Navigator.pop(context);
          ref.read(withdrawProvider.notifier).withdraw(montant);
        },
      ),
    );
  }
}

// ─── Écran Virement ───────────────────────────────────────────

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _destIdController = TextEditingController();
  final _montantController = TextEditingController();

  @override
  void dispose() {
    _destIdController.dispose();
    _montantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transferProvider);
    final accountState = ref.watch(accountProvider).valueOrNull;
    final compteId = accountState?.profile?.compteId ?? '';

    ref.listen<OperationState>(transferProvider, (_, next) {
      if (next.isSuccess) {
        ref.read(accountProvider.notifier).refreshAccount();
        context.push('/operation-result', extra: next.result);
      } else if (next.hasError) {
        AppSnackbar.show(
          context,
          message: next.errorMessage!,
          type: next.isFraudBlocked
              ? SnackbarType.warning
              : SnackbarType.error,
        );
        ref.read(transferProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Virement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SoldeInfo(account: accountState?.account),
              const SizedBox(height: 24),
              const _OperationIcon(
                icon: Icons.swap_horiz,
                color: AppColors.blue,
                label: 'Virement',
              ),
              const SizedBox(height: 24),

              // Compte source — pré-rempli et non modifiable
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.greenBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance, color: AppColors.green, size: 18),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Compte source',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.grey,
                            fontFamily: 'Inter',
                          ),
                        ),
                        Text(
                          compteId,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.green,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.lock_outline, color: AppColors.grey, size: 16),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Compte destinataire
              AppTextField(
                id: 'transfer_dest_id',
                controller: _destIdController,
                label: 'Compte destinataire',
                hint: 'Ex: CHQ-2200',
                prefixIcon: Icons.person_outline,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
                  _UpperCaseTextFormatter(),
                ],
                enabled: !state.isLoading,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Compte destinataire requis';
                  }
                  if (v.trim() == compteId) {
                    return 'Le compte destinataire ne peut pas être votre propre compte';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              AmountTextField(
                id: 'transfer_amount',
                controller: _montantController,
                enabled: !state.isLoading,
              ),
              const SizedBox(height: 32),

              AppButton(
                id: 'transfer_confirm_btn',
                label: 'Confirmer le virement',
                isLoading: state.isLoading,
                onPressed: state.isLoading ? null : _showConfirmation,
                icon: Icons.swap_horiz,
                backgroundColor: AppColors.blue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfirmation() {
    if (!_formKey.currentState!.validate()) return;
    final destId = _destIdController.text.trim();
    final montant = double.parse(_montantController.text.trim());

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ConfirmationSheet(
        title: 'Confirmer le virement',
        isDebit: true,
        details: [
          _ConfirmDetail(label: 'Type', value: 'Virement'),
          _ConfirmDetail(label: 'Vers', value: destId),
          _ConfirmDetail(
            label: 'Montant',
            value: FormatUtils.formatBif(montant),
          ),
        ],
        onConfirm: () {
          Navigator.pop(context);
          ref
              .read(transferProvider.notifier)
              .transfer(destId: destId, montant: montant);
        },
      ),
    );
  }
}

// ─── Widgets partagés ─────────────────────────────────────────

class _SoldeInfo extends StatelessWidget {
  final BankAccount? account;

  const _SoldeInfo({this.account});

  @override
  Widget build(BuildContext context) {
    if (account == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Solde disponible',
            style: TextStyle(color: AppColors.grey, fontSize: 13, fontFamily: 'Inter'),
          ),
          Text(
            FormatUtils.formatBif(account!.soldeDisponible),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _OperationIcon({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 36),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _ConfirmDetail {
  final String label;
  final String value;

  const _ConfirmDetail({required this.label, required this.value});
}

/// Feuille de confirmation avant toute transaction
class _ConfirmationSheet extends StatelessWidget {
  final String title;
  final List<_ConfirmDetail> details;
  final VoidCallback onConfirm;
  final bool isDebit;

  const _ConfirmationSheet({
    required this.title,
    required this.details,
    required this.onConfirm,
    this.isDebit = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 160),
            decoration: BoxDecoration(
              color: AppColors.grey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ...details.map((d) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(d.label, style: const TextStyle(color: AppColors.grey)),
                    Text(
                      d.value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.blueBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.security, color: AppColors.blue, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'L\'IA anti-fraude analysera cette opération.',
                    style: TextStyle(color: AppColors.blue, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            key: const Key('confirm_operation_btn'),
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDebit ? AppColors.red : AppColors.green,
            ),
            child: const Text('Confirmer'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }
}

/// Formateur majuscules pour les IDs de compte
class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
