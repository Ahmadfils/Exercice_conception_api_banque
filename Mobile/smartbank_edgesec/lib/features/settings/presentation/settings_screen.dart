import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_provider.dart';
import '../../edge_cloud/domain/edge_cloud_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final edgeInfo = ref.watch(edgeCloudProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section Apparence
          _buildSectionHeader(context, 'Apparence & Ergonomie'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text(
                    'Mode Sombre (Dark Theme)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Basé strictement sur la palette des 6 couleurs autorisées',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                  secondary: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: isDark ? AppColors.blue : AppColors.grey,
                  ),
                  value: isDark,
                  activeColor: AppColors.green,
                  onChanged: (val) {
                    ref.read(themeProvider.notifier).toggleTheme(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section Réseau & Infrastructure
          _buildSectionHeader(context, 'Environnement & API'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.hub_outlined, color: AppColors.blue),
                  title: const Text(
                    'Point de terminaison actif',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    edgeInfo.activeUrl,
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
                  onTap: () => context.push('/edge-status'),
                ),
                const Divider(height: 1, color: AppColors.grey),
                ListTile(
                  leading: const Icon(Icons.speed, color: AppColors.green),
                  title: const Text(
                    'Délai de synchronisation Edge',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: const Text(
                    '10 secondes (fixedDelay = 10000ms)',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section Sécurité DevSecOps
          _buildSectionHeader(context, 'Sécurité DevSecOps'),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.enhanced_encryption_outlined,
                      color: AppColors.green),
                  title: Text(
                    'Chiffrement des jetons JWT',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Android Keystore (AES-GCM 256 bits)',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ),
                const Divider(height: 1, color: AppColors.grey),
                const ListTile(
                  leading: Icon(Icons.timer_outlined, color: AppColors.grey),
                  title: Text(
                    'Durée de session titulaire',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    '15 minutes (révocation automatique)',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ),
                const Divider(height: 1, color: AppColors.grey),
                const ListTile(
                  leading: Icon(Icons.shield_outlined, color: AppColors.blue),
                  title: Text(
                    'Politique anti-brute-force',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    '5 échecs de PIN max → verrouillage 15 min (HTTP 423)',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Thématique Académique
          _buildSectionHeader(context, 'À propos & Thèse académique'),
          Card(
            color: AppColors.black,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'SmartBank EdgeSec v1.0.0',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '« Microservices et DevSecOps à l\'ère de l\'Intelligence Artificielle et de l\'Edge Cloud Computing »',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontStyle: FontStyle.italic,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Backend Spring Boot, ONNX Runtime (Random Forest), Edge Node Burundi, Cloud Render Europe.',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.grey,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
