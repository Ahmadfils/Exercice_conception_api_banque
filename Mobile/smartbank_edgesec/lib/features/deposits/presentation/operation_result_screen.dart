import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/models/bank_models.dart';
import '../../../shared/widgets/app_button.dart';

/// Écran d'affichage du résultat d'une opération bancaire (Dépôt, Retrait, Virement).
///
/// Prend en compte la distinction fondamentale entre :
/// - Opération traitée directement par le Cloud Central
/// - Opération enregistrée en Edge Local (file de synchronisation vers le Cloud)
/// - Opération bloquée par le modèle Random Forest ONNX (IA anti-fraude)
class OperationResultScreen extends StatelessWidget {
  final EdgeCloudStatus? status;

  const OperationResultScreen({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final edgeStatus = status?.status ?? EdgeSyncStatus.unknown;
    final isEdgePending = edgeStatus == EdgeSyncStatus.pending;
    final isFraudBlocked = edgeStatus == EdgeSyncStatus.fraudBlocked;
    final isCloud = edgeStatus == EdgeSyncStatus.processedCloud;

    // Détermination de l'état visuel selon les 6 couleurs strictes
    final (icon, color, title, subtitle) = switch (edgeStatus) {
      EdgeSyncStatus.pending => (
          Icons.schedule,
          AppColors.blue,
          'Opération enregistrée (Edge Local)',
          'Votre demande a été traitée par le nœud Edge au Burundi. Elle sera synchronisée avec le serveur Cloud dès que la connectivité le permettra (intervalle : 10s).'
        ),
      EdgeSyncStatus.processedCloud => (
          Icons.check_circle_outline,
          AppColors.green,
          'Opération confirmée (Cloud Central)',
          'Votre transaction a été validée et enregistrée avec succès par le serveur central.'
        ),
      EdgeSyncStatus.fraudBlocked => (
          Icons.shield_outlined,
          AppColors.red,
          'Transaction bloquée par l\'IA Anti-Fraude',
          'Le modèle Random Forest ONNX a détecté un risque anormal d\'après le contexte d\'exécution (seuil > 0.517). Contactez votre agence.'
        ),
      _ => (
          Icons.info_outline,
          AppColors.grey,
          'Opération terminée',
          status?.message ?? 'Le statut exact n\'a pas pu être déterminé.'
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat de l\'opération'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 1),

              // Icône d'état animée
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Icon(icon, size: 54, color: color),
                ),
              ),
              const SizedBox(height: 24),

              // Titre
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
              const SizedBox(height: 12),

              // Sous-titre explicatif
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey,
                    ),
              ),
              const SizedBox(height: 28),

              // Carte récapitulative
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      if (status?.montant != null) ...[
                        _buildRow(
                          context,
                          'Montant',
                          FormatUtils.formatBif(status!.montant!),
                          highlight: true,
                        ),
                        const Divider(color: AppColors.grey),
                      ],
                      if (status?.operationType != null) ...[
                        _buildRow(
                          context,
                          'Type',
                          status!.operationType!,
                        ),
                        const Divider(color: AppColors.grey),
                      ],
                      _buildRow(
                        context,
                        'Routage',
                        isEdgePending
                            ? 'Nœud Edge (Burundi)'
                            : (isCloud ? 'Cloud Central (Render)' : 'Automatique'),
                      ),
                      const Divider(color: AppColors.grey),
                      _buildRow(
                        context,
                        'Horodatage',
                        FormatUtils.formatDateTime(status?.timestamp ?? DateTime.now()),
                      ),
                      if (status?.message != null && status!.message!.isNotEmpty) ...[
                        const Divider(color: AppColors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'Message serveur : ${status!.message}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // Actions
              if (isFraudBlocked) ...[
                AppButton(
                  label: 'Comprendre le blocage IA',
                  icon: Icons.security,
                  onPressed: () => context.push('/fraud-alert'),
                ),
                const SizedBox(height: 12),
              ],

              AppButton(
                label: 'Retour au tableau de bord',
                onPressed: () => context.go('/dashboard'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
                  color: highlight ? AppColors.green : null,
                ),
          ),
        ],
      ),
    );
  }
}
