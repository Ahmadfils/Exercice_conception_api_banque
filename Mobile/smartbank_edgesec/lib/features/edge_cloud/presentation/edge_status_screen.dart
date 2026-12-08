import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/config/api_config.dart';
import '../../../shared/widgets/app_button.dart';
import '../domain/edge_cloud_provider.dart';

/// Écran de supervision et de contrôle de l'Architecture Hybride Edge-Cloud.
///
/// Thématique académique :
/// « Microservices et DevSecOps à l'ère de l'Intelligence Artificielle et de l'Edge Cloud Computing ».
///
/// Fonctionnement Hybride :
/// - **Priorité absolue au Nœud Edge Burundi** (Spring Boot + MySQL XAMPP local)
///   pour minimiser la latence et rapprocher les services bancaires des utilisateurs.
/// - **Basculement automatique (Failover)** vers le Cloud Central Render (Europe)
///   dès que le nœud local est injoignable.
/// - **Restauration automatique (Vice-versa)** vers l'Edge dès sa réapparition.
class EdgeStatusScreen extends ConsumerWidget {
  const EdgeStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edgeInfo = ref.watch(edgeCloudProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Architecture Hybride Edge-Cloud'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Sonder les 2 nœuds',
            onPressed: () => ref.read(edgeCloudProvider.notifier).probeNodes(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bandeau d'état global du routage hybride
            _buildStatusHeader(context, edgeInfo),
            const SizedBox(height: 20),

            // Bouton de diagnostic instantané
            OutlinedButton.icon(
              icon: const Icon(Icons.network_check, color: AppColors.green),
              label: const Text(
                'Tester la connectivité des deux nœuds en simultané',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.green),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () =>
                  ref.read(edgeCloudProvider.notifier).probeNodes(),
            ),
            const SizedBox(height: 20),

            // Nœud 1 : Nœud Edge Burundi (Prioritaire)
            _buildEdgeCard(context, edgeInfo),
            const SizedBox(height: 16),

            // Nœud 2 : Cloud Central Render (Repli & Sync)
            _buildCloudCard(context, edgeInfo),
            const SizedBox(height: 16),

            // Mécanisme de synchronisation
            _buildSyncCycleCard(context, edgeInfo),
            const SizedBox(height: 24),

            // Politique de routage hybride
            Text(
              'Mode d\'exécution réseau',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildEnvironmentSelector(context, ref, edgeInfo),
            const SizedBox(height: 24),

            // Avertissement DevSecOps & Tolérance aux pannes
            Card(
              color: AppColors.black,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.security,
                      color: AppColors.green,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tolérance aux Pannes & DevSecOps',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'En mode Hybride, le Nœud Edge au Burundi est interrogé en premier '
                            'pour garantir un temps de réponse instantané aux utilisateurs locaux. '
                            'En cas d\'indisponibilité ou d\'absence de Wi-Fi local, l\'application '
                            'rejoue la requête de façon transparente sur le Cloud Central Render Europe.',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(BuildContext context, EdgeCloudInfo info) {
    final (color, title, subtitle) = switch (info.connectionState) {
      EdgeConnectionState.connectedEdge => (
        AppColors.blue,
        'Actif : Nœud Edge Burundi (Local basse latence)',
        'Trafic routé sur le nœud local au Burundi. Rapprochement optimal des données.',
      ),
      EdgeConnectionState.connectedCloud => (
        AppColors.green,
        'Actif : Cloud Central Render Europe (Repli)',
        'Nœud Edge injoignable — Basculement automatique et continu sur le serveur central.',
      ),
      EdgeConnectionState.offline => (
        AppColors.red,
        'Hors-ligne (Aucun nœud accessible)',
        'Vérifiez la connexion Wi-Fi ou mobile de votre appareil.',
      ),
      EdgeConnectionState.checking => (
        AppColors.grey,
        'Sonde des deux nœuds en cours...',
        'Évaluation de la latence Edge Burundi et Cloud Render.',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            info.connectionState == EdgeConnectionState.offline
                ? Icons.signal_wifi_bad
                : Icons.hub,
            size: 36,
            color: color,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEdgeCard(BuildContext context, EdgeCloudInfo info) {
    final isCurrent = info.isEdgeActive;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.router,
                  color: isCurrent ? AppColors.blue : AppColors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Nœud Edge Burundi (Local)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isCurrent ? AppColors.blue : null,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.blue, width: 1),
                  ),
                  child: const Text(
                    'PRIORITAIRE',
                    style: TextStyle(
                      color: AppColors.blue,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isCurrent) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'EN COURS',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              'Objectif',
              'Rapprochement utilisateur & faible latence',
            ),
            _buildDetailRow('Hôte', 'Edge Node Spring Boot (Port 8089)'),
            _buildDetailRow('URL', ApiConfig.edgeBaseUrl),
            _buildDetailRow('Base locale', 'MySQL XAMPP Local'),
            _buildDetailRow('File d\'attente', 'edge_sync_queue (JPA)'),
            _buildDetailRow(
              'IA Inférence',
              'ONNX Runtime local (fraud_model.onnx)',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudCard(BuildContext context, EdgeCloudInfo info) {
    final isCurrent = info.isCloudActive;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.cloud_outlined,
                  color: isCurrent ? AppColors.green : AppColors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cloud Central Render (Europe)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isCurrent ? AppColors.green : null,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.green, width: 1),
                  ),
                  child: const Text(
                    'REPLI / SYNC',
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isCurrent) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'EN COURS',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              'Rôle',
              'Source centrale & Repli automatique (Failover)',
            ),
            _buildDetailRow('Fournisseur', 'Render (Région Europe, HTTPS)'),
            _buildDetailRow('URL', ApiConfig.cloudBaseUrl),
            _buildDetailRow('Base Cloud', 'Clever Cloud MySQL'),
            _buildDetailRow(
              'Rôle Sync',
              'Réception idempotente via POST /sync/operation',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncCycleCard(BuildContext context, EdgeCloudInfo info) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.sync_alt, color: AppColors.grey),
                SizedBox(width: 8),
                Text(
                  'Protocole de Synchronisation Edge → Cloud',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow('Service', 'EdgeCloudSyncService (@Scheduled)'),
            _buildDetailRow('Cadence', '10 secondes (fixedDelay = 10000ms)'),
            _buildDetailRow(
              'Cycle',
              'PENDING → SYNCED (ou FAILED avec réessai)',
            ),
            _buildDetailRow(
              'Sécurité',
              'ROLE_EDGE_SYNC (JWT B2B interne dédié)',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnvironmentSelector(
    BuildContext context,
    WidgetRef ref,
    EdgeCloudInfo info,
  ) {
    return Column(
      children: [
        _buildEnvTile(
          context: context,
          title: 'Mode Hybride Automatique (Recommandé)',
          subtitle:
              'Edge Burundi prioritaire + Failover transparent Render Europe',
          isSelected: info.environment == ApiEnvironment.hybrid,
          onTap: () => ref
              .read(edgeCloudProvider.notifier)
              .switchEnvironment(ApiEnvironment.hybrid),
        ),
        const SizedBox(height: 8),
        _buildEnvTile(
          context: context,
          title: 'Forcer Nœud Edge Burundi (Local)',
          subtitle: ApiConfig.edgeBaseUrl,
          isSelected: info.environment == ApiEnvironment.edge,
          onTap: () => ref
              .read(edgeCloudProvider.notifier)
              .switchEnvironment(ApiEnvironment.edge),
        ),
        const SizedBox(height: 8),
        _buildEnvTile(
          context: context,
          title: 'Forcer Cloud Central Render (Europe)',
          subtitle: ApiConfig.cloudBaseUrl,
          isSelected: info.environment == ApiEnvironment.cloud,
          onTap: () => ref
              .read(edgeCloudProvider.notifier)
              .switchEnvironment(ApiEnvironment.cloud),
        ),
        const SizedBox(height: 8),
        _buildEnvTile(
          context: context,
          title: 'Émulateur Android (PC Hôte 10.0.2.2)',
          subtitle: ApiConfig.emulatorBaseUrl,
          isSelected: info.environment == ApiEnvironment.emulator,
          onTap: () => ref
              .read(edgeCloudProvider.notifier)
              .switchEnvironment(ApiEnvironment.emulator),
        ),
      ],
    );
  }

  Widget _buildEnvTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.green
                : AppColors.grey.withOpacity(0.5),
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? AppColors.green.withOpacity(0.06) : null,
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.green : AppColors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                      color: isSelected ? AppColors.green : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
