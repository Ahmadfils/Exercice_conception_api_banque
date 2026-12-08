import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/models/bank_models.dart';
import '../../accounts/domain/account_provider.dart';
import '../../auth/domain/client_session_provider.dart';
import '../../edge_cloud/presentation/edge_status_badge.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountAsync = ref.watch(accountProvider);
    final session = ref.watch(clientSessionProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour${session?.titulaire != null ? ", ${session!.titulaire!.split(' ').first}" : ""}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.grey,
                    fontWeight: FontWeight.w400,
                  ),
            ),
            Text(
              session?.compteId ?? '',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.grey,
                  ),
            ),
          ],
        ),
        actions: [
          const EdgeStatusBadge(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: () =>
            ref.read(accountProvider.notifier).refresh(),
        child: accountAsync.when(
          loading: () => const _DashboardSkeleton(),
          error: (e, _) => _ErrorView(
            message: e.toString(),
            onRetry: () =>
                ref.read(accountProvider.notifier).refresh(),
          ),
          data: (state) {
            if (state.isLoading && !state.hasData) {
              return const _DashboardSkeleton();
            }
            if (state.hasError && !state.hasData) {
              return _ErrorView(
                message: state.errorMessage!,
                onRetry: () =>
                    ref.read(accountProvider.notifier).refresh(),
              );
            }
            return _DashboardContent(
              account: state.account!,
              profile: state.profile!,
            );
          },
        ),
      ),
    );
  }
}

// ─── Contenu principal ────────────────────────────────────────

class _DashboardContent extends ConsumerWidget {
  final BankAccount account;
  final ClientProfile profile;

  const _DashboardContent({
    required this.account,
    required this.profile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // ─── Carte de solde ──────────────────────────────────
        _BalanceCard(account: account),

        const SizedBox(height: 24),

        // ─── Actions rapides ─────────────────────────────────
        Text(
          'Opérations',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _QuickActionsGrid(),

        const SizedBox(height: 24),

        // ─── Graphique mini (dernières opérations) ────────────
        _MiniHistoryChart(compteId: account.id),

        const SizedBox(height: 16),

        // ─── Dernières opérations ────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Activité récente',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => context.push('/history'),
              child: const Text('Voir tout'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _RecentOperations(compteId: account.id),
      ],
    );
  }
}

// ─── Carte de solde ───────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  final BankAccount account;

  const _BalanceCard({required this.account});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Solde disponible',
                style: TextStyle(
                  color: AppColors.whiteMuted,
                  fontSize: 14,
                  fontFamily: 'Inter',
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      color: AppColors.white,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'BIF',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            FormatUtils.formatBif(account.solde),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              fontFamily: 'Inter',
            ),
          ),
          if (account.enDecouvert)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'En découvert',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: AppColors.white.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BalanceStat(
                label: 'Plafond crédit',
                value: FormatUtils.formatBif(account.plafondCredit),
              ),
              _BalanceStat(
                label: 'Disponible total',
                value: FormatUtils.formatBif(account.soldeDisponible),
                alignRight: true,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'N° ${account.id}',
            style: const TextStyle(
              color: AppColors.whiteMuted,
              fontSize: 12,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final String value;
  final bool alignRight;

  const _BalanceStat({
    required this.label,
    required this.value,
    this.alignRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.whiteMuted,
            fontSize: 11,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}

// ─── Grille d'actions rapides ─────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      children: const [
        _QuickAction(
          id: 'dash_deposit_btn',
          icon: Icons.add_circle_outline,
          label: 'Dépôt',
          route: '/deposit',
          color: AppColors.green,
        ),
        _QuickAction(
          id: 'dash_withdraw_btn',
          icon: Icons.remove_circle_outline,
          label: 'Retrait',
          route: '/withdraw',
          color: AppColors.red,
        ),
        _QuickAction(
          id: 'dash_transfer_btn',
          icon: Icons.swap_horiz,
          label: 'Virement',
          route: '/transfer',
          color: AppColors.blue,
        ),
        _QuickAction(
          id: 'dash_history_btn',
          icon: Icons.history,
          label: 'Historique',
          route: '/history',
          color: AppColors.grey,
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String id;
  final IconData icon;
  final String label;
  final String route;
  final Color color;

  const _QuickAction({
    required this.id,
    required this.icon,
    required this.label,
    required this.route,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: Key(id),
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Mini graphique (Flux journaliers Entrées / Sorties) ─────

class _DailyFlow {
  final DateTime date;
  final String label;
  final double entrees;
  final double sorties;

  const _DailyFlow({
    required this.date,
    required this.label,
    required this.entrees,
    required this.sorties,
  });
}

class _MiniHistoryChart extends ConsumerWidget {
  final String compteId;

  const _MiniHistoryChart({required this.compteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final histAsync = ref.watch(historyProvider(compteId));
    final theme = Theme.of(context);

    return histAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (ops) {
        if (ops.isEmpty) return const SizedBox.shrink();

        final dailyFlows = _computeDailyFlows(ops);
        if (dailyFlows.isEmpty) return const SizedBox.shrink();

        // Calcul du maximum pour calibrer l'échelle Y
        double maxFlux = 0;
        for (final d in dailyFlows) {
          if (d.entrees > maxFlux) maxFlux = d.entrees;
          if (d.sorties > maxFlux) maxFlux = d.sorties;
        }
        if (maxFlux <= 0) return const SizedBox.shrink();

        final maxY = maxFlux * 1.25;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aperçu des flux',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: SizedBox(
                  height: 150,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            if (groupIndex >= dailyFlows.length) return null;
                            final flow = dailyFlows[groupIndex];
                            final isEntree = rod.color == AppColors.green;
                            final type = isEntree ? 'Entrée' : 'Sortie';
                            final montant = isEntree ? flow.entrees : flow.sorties;
                            return BarTooltipItem(
                              '${flow.label}\n$type : ${FormatUtils.formatBif(montant)}',
                              const TextStyle(
                                color: AppColors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                        ),
                      ),
                      barGroups: _buildDailyBarGroups(dailyFlows, maxY),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= dailyFlows.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  dailyFlows[idx].label,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.grey,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.greyLight,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _ChartLegend(color: AppColors.green, label: 'Entrées'),
                const SizedBox(width: 16),
                _ChartLegend(color: AppColors.red, label: 'Sorties'),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Agrège les opérations par jour calendaire réel (chronologique de gauche à droite)
  List<_DailyFlow> _computeDailyFlows(List<BankOperation> ops) {
    final Map<String, ({DateTime date, double entrees, double sorties})> map = {};

    for (final op in ops) {
      final d = op.dateOperation.toLocal();
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final current = map[key] ?? (date: DateTime(d.year, d.month, d.day), entrees: 0.0, sorties: 0.0);

      if (op.isCredit) {
        map[key] = (date: current.date, entrees: current.entrees + op.montant, sorties: current.sorties);
      } else if (op.isDebit) {
        map[key] = (date: current.date, entrees: current.entrees, sorties: current.sorties + op.montant);
      }
    }

    // Trier chronologiquement (du plus ancien au plus récent)
    final sortedEntries = map.values.toList()..sort((a, b) => a.date.compareTo(b.date));

    // Conserver au maximum les 5 derniers jours actifs
    final recent = sortedEntries.length > 5
        ? sortedEntries.sublist(sortedEntries.length - 5)
        : sortedEntries;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    return recent.map((item) {
      String label;
      if (item.date == today) {
        label = 'Auj.';
      } else if (item.date == yesterday) {
        label = 'Hier';
      } else {
        label = '${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}';
      }

      return _DailyFlow(
        date: item.date,
        label: label,
        entrees: item.entrees,
        sorties: item.sorties,
      );
    }).toList();
  }

  List<BarChartGroupData> _buildDailyBarGroups(List<_DailyFlow> flows, double maxY) {
    // Hauteur minimale visible pour éviter les points aplatis bizarres
    final minVisibleHeight = maxY * 0.04;

    return List.generate(flows.length, (i) {
      final f = flows[i];
      final rods = <BarChartRodData>[];

      if (f.entrees > 0) {
        final toY = f.entrees < minVisibleHeight ? minVisibleHeight : f.entrees;
        rods.add(BarChartRodData(
          toY: toY,
          color: AppColors.green,
          width: 10,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ));
      }

      if (f.sorties > 0) {
        final toY = f.sorties < minVisibleHeight ? minVisibleHeight : f.sorties;
        rods.add(BarChartRodData(
          toY: toY,
          color: AppColors.red,
          width: 10,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ));
      }

      return BarChartGroupData(x: i, barRods: rods, barsSpace: 4);
    });
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.grey,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}

// ─── Opérations récentes ──────────────────────────────────────

class _RecentOperations extends ConsumerWidget {
  final String compteId;

  const _RecentOperations({required this.compteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final histAsync = ref.watch(historyProvider(compteId));

    return histAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(color: AppColors.green),
        ),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          'Impossible de charger les opérations.',
          style: TextStyle(color: AppColors.grey),
        ),
      ),
      data: (ops) {
        if (ops.isEmpty) {
          return const _EmptyHistory();
        }
        final recent = ops.take(5).toList();
        return Column(
          children: recent
              .map((op) => _OperationTile(operation: op))
              .toList(),
        );
      },
    );
  }
}

class _OperationTile extends StatelessWidget {
  final BankOperation operation;

  const _OperationTile({required this.operation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCredit = operation.isCredit;
    final color = isCredit ? AppColors.green : AppColors.red;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _OperationDetailSheet(operation: operation),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _operationIcon(operation.type),
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    FormatUtils.operationLabel(operation.type),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    FormatUtils.formatRelative(operation.dateOperation),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${FormatUtils.operationSign(operation.type)}${FormatUtils.formatBif(operation.montant)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _operationIcon(String type) {
    switch (type.toUpperCase()) {
      case 'DEPOT':
        return Icons.arrow_downward;
      case 'RETRAIT':
        return Icons.arrow_upward;
      case 'VIREMENT':
        return Icons.swap_horiz;
      case 'AUTORISATION_CREDIT':
        return Icons.credit_score;
      default:
        return Icons.receipt_outlined;
    }
  }
}

// ─── Détail opération (modal) ─────────────────────────────────

class _OperationDetailSheet extends StatelessWidget {
  final BankOperation operation;

  const _OperationDetailSheet({required this.operation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCredit = operation.isCredit;
    final color = isCredit ? AppColors.green : AppColors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l\'opération'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                  color: color,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${FormatUtils.operationSign(operation.type)}${FormatUtils.formatBif(operation.montant)}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Center(
              child: Text(
                FormatUtils.operationLabel(operation.type),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.grey,
                ),
              ),
            ),
            const SizedBox(height: 32),
            _DetailRow(label: 'Numéro', value: '#${operation.id}'),
            _DetailRow(
              label: 'Date',
              value: FormatUtils.formatDateTime(operation.dateOperation),
            ),
            _DetailRow(
              label: 'Compte source',
              value: operation.compteSourceId,
            ),
            if (operation.compteDestinationId != null)
              _DetailRow(
                label: 'Compte destinataire',
                value: operation.compteDestinationId!,
              ),
            _DetailRow(
              label: 'Type',
              value: FormatUtils.operationLabel(operation.type),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.grey)),
          Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── État vide ────────────────────────────────────────────────

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.history, size: 48, color: AppColors.grey),
          const SizedBox(height: 12),
          Text(
            'Aucune opération pour l\'instant',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey,
                ),
          ),
        ],
      ),
    );
  }
}

// ─── État d'erreur ────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton loader ──────────────────────────────────────────

class _DashboardSkeleton extends StatefulWidget {
  const _DashboardSkeleton();

  @override
  State<_DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<_DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Shimmer(height: 180, width: double.infinity, opacity: _animation.value),
          const SizedBox(height: 24),
          _Shimmer(height: 20, width: 120, opacity: _animation.value),
          const SizedBox(height: 12),
          _Shimmer(height: 90, width: double.infinity, opacity: _animation.value),
          const SizedBox(height: 24),
          _Shimmer(height: 160, width: double.infinity, opacity: _animation.value),
        ],
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double height;
  final double width;
  final double opacity;

  const _Shimmer({
    required this.height,
    required this.width,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.grey.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
