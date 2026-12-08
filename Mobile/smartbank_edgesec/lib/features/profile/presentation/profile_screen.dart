import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/widgets/app_button.dart';
import '../../accounts/domain/account_provider.dart';
import '../../auth/domain/client_session_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountState = ref.watch(accountProvider).valueOrNull;
    final session = ref.watch(clientSessionProvider).valueOrNull;

    final titulaire = accountState?.profile?.titulaire ??
        session?.titulaire ??
        'Titulaire';
    final compteId = accountState?.account?.id ?? session?.compteId ?? 'N/A';
    final solde = accountState?.account?.solde ?? 0.0;
    final credit = accountState?.account?.plafondCredit ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Avatar & Identité
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.blue.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.blue, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        titulaire.isNotEmpty ? titulaire[0].toUpperCase() : 'C',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    titulaire,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.grey.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Compte : $compteId',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Carte d'informations financières
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoRow(
                      context,
                      'Solde disponible',
                      FormatUtils.formatBif(solde),
                      highlight: true,
                    ),
                    const Divider(color: AppColors.grey),
                    _buildInfoRow(
                      context,
                      'Plafond de crédit autorisé',
                      FormatUtils.formatBif(credit),
                    ),
                    const Divider(color: AppColors.grey),
                    _buildInfoRow(
                      context,
                      'Type de compte',
                      'Compte Chèque Courant (CHQ)',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Menu Options & Sécurité
            Card(
              child: Column(
                children: [
                  _buildMenuTile(
                    context,
                    icon: Icons.vpn_key_outlined,
                    iconColor: AppColors.blue,
                    title: 'Modifier le code PIN',
                    subtitle: 'Sécurité de votre accès bancaire',
                    onTap: () => context.push('/change-pin'),
                  ),
                  const Divider(height: 1, color: AppColors.grey),
                  _buildMenuTile(
                    context,
                    icon: Icons.router_outlined,
                    iconColor: AppColors.green,
                    title: 'Infrastructure Edge / Cloud',
                    subtitle: 'Burundi Local vs Render Europe',
                    onTap: () => context.push('/edge-status'),
                  ),
                  const Divider(height: 1, color: AppColors.grey),
                  _buildMenuTile(
                    context,
                    icon: Icons.shield_outlined,
                    iconColor: AppColors.blue,
                    title: 'IA Anti-Fraude (ONNX)',
                    subtitle: 'Surveillance Random Forest',
                    onTap: () => context.push('/fraud-alert'),
                  ),
                  const Divider(height: 1, color: AppColors.grey),
                  _buildMenuTile(
                    context,
                    icon: Icons.settings_outlined,
                    iconColor: AppColors.grey,
                    title: 'Paramètres & Thème',
                    subtitle: 'Préférences et environnement',
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bouton Déconnexion
            AppButton(
              label: 'Se déconnecter',
              icon: Icons.logout,
              backgroundColor: AppColors.red,
              onPressed: () => _confirmLogout(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: highlight ? AppColors.green : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.grey, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
      onTap: onTap,
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter de SmartBank EdgeSec ?',
        ),
        actions: [
          TextButton(
            child: const Text('Annuler', style: TextStyle(color: AppColors.grey)),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text('Déconnexion',
                style: TextStyle(color: AppColors.red, fontWeight: FontWeight.bold)),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(clientSessionProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
    );
  }
}
