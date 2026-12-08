import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../domain/edge_cloud_provider.dart';

/// Badge compact affiché dans l'AppBar pour indiquer l'infrastructure active :
/// - Vert : Connecté Cloud Central (Render Europe)
/// - Bleu : Connecté Edge Node (Burundi)
/// - Rouge : Hors ligne / Déconnecté
class EdgeStatusBadge extends ConsumerWidget {
  const EdgeStatusBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edgeInfo = ref.watch(edgeCloudProvider);

    final (color, label, icon) = switch (edgeInfo.connectionState) {
      EdgeConnectionState.connectedCloud => (
          AppColors.green,
          'CLOUD',
          Icons.cloud_done_outlined,
        ),
      EdgeConnectionState.connectedEdge => (
          AppColors.blue,
          'EDGE',
          Icons.router_outlined,
        ),
      EdgeConnectionState.offline => (
          AppColors.red,
          'HORS-LIGNE',
          Icons.cloud_off_outlined,
        ),
      EdgeConnectionState.checking => (
          AppColors.grey,
          'SYNC',
          Icons.sync,
        ),
    };

    return InkWell(
      onTap: () => context.push('/edge-status'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
