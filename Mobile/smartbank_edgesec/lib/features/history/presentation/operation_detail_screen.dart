import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/models/bank_models.dart';
import '../../../shared/widgets/app_button.dart';

class OperationDetailScreen extends StatelessWidget {
  final BankOperation operation;

  const OperationDetailScreen({super.key, required this.operation});

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (operation.type) {
      BankOperation.depot => (
          Icons.arrow_downward,
          AppColors.green,
          'Dépôt d\'espèces'
        ),
      BankOperation.retrait => (
          Icons.arrow_upward,
          AppColors.red,
          'Retrait d\'espèces'
        ),
      BankOperation.virement => (
          Icons.swap_horiz,
          AppColors.blue,
          'Virement bancaire'
        ),
      BankOperation.autorisationCredit => (
          Icons.verified_outlined,
          AppColors.grey,
          'Autorisation de crédit'
        ),
      _ => (Icons.payment, AppColors.grey, operation.type),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l\'opération'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // En-tête type reçu
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(icon, color: color, size: 36),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              FormatUtils.formatBif(operation.montant),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),

            // Carte de reçu
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    _buildRow(context, 'Référence de transaction',
                        '#${operation.id}'),
                    const Divider(color: AppColors.grey),
                    _buildRow(
                      context,
                      'Date & Heure',
                      FormatUtils.formatDateTime(operation.dateOperation),
                    ),
                    const Divider(color: AppColors.grey),
                    _buildRow(
                      context,
                      'Compte source',
                      operation.compteSourceId,
                    ),
                    if (operation.compteDestinationId != null) ...[
                      const Divider(color: AppColors.grey),
                      _buildRow(
                        context,
                        'Compte destinataire',
                        operation.compteDestinationId!,
                        highlight: true,
                      ),
                    ],
                    const Divider(color: AppColors.grey),
                    _buildRow(
                      context,
                      'Canal bancaire',
                      'Mobile App (EdgeSec)',
                    ),
                    const Divider(color: AppColors.grey),
                    _buildRow(
                      context,
                      'Authentification',
                      'JWT CLIENT (Sécurisé)',
                    ),
                    const Divider(color: AppColors.grey),
                    _buildRow(
                      context,
                      'Contrôle anti-fraude',
                      'Random Forest ONNX (Validé)',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Boutons d'action
            AppButton(
              label: 'Retour',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value,
      {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              color: highlight ? AppColors.blue : null,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
