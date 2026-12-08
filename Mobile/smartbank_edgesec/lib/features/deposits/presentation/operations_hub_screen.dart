import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../accounts/domain/account_provider.dart';

class OperationsHubScreen extends ConsumerWidget {
  const OperationsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountState = ref.watch(accountProvider).valueOrNull;
    final solde = accountState?.account?.solde ?? 0.0;
    final credit = accountState?.account?.plafondCredit ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Opérations bancaires'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Solde disponible résumé
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Solde actuel disponible',
                          style: TextStyle(color: AppColors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          FormatUtils.formatBif(solde),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Plafond crédit',
                          style: TextStyle(color: AppColors.grey, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          FormatUtils.formatBif(credit),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Cartes d'action
            _buildOperationCard(
              context,
              title: 'Dépôt d\'espèces',
              subtitle: 'Créditer des fonds sur votre compte courant',
              icon: Icons.arrow_downward,
              color: AppColors.green,
              onTap: () => context.push('/deposit'),
            ),
            const SizedBox(height: 16),

            _buildOperationCard(
              context,
              title: 'Retrait d\'espèces',
              subtitle: 'Débiter des fonds (vérification solde & crédit)',
              icon: Icons.arrow_upward,
              color: AppColors.red,
              onTap: () => context.push('/withdraw'),
            ),
            const SizedBox(height: 16),

            _buildOperationCard(
              context,
              title: 'Virement de compte à compte',
              subtitle: 'Transférer des fonds vers un compte destinataire',
              icon: Icons.swap_horiz,
              color: AppColors.blue,
              onTap: () => context.push('/transfer'),
            ),
            const SizedBox(height: 24),

            // Note de sécurité
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.grey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.shield_outlined, color: AppColors.grey, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Toutes les opérations font l\'objet d\'un contrôle anti-fraude '
                      'en temps réel par le modèle Random Forest ONNX côté serveur.',
                      style: TextStyle(color: AppColors.grey, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOperationCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
