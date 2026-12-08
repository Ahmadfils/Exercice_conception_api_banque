import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/models/bank_models.dart';
import '../domain/history_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des opérations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(historyProvider.notifier).refresh(),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (val) =>
                  ref.read(historyProvider.notifier).setSearchQuery(val),
              decoration: InputDecoration(
                hintText: 'Rechercher par montant, compte...',
                prefixIcon: const Icon(Icons.search, color: AppColors.grey),
                isDense: true,
                filled: true,
                fillColor: AppColors.grey.withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.grey.withOpacity(0.4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.blue, width: 2),
                ),
              ),
            ),
          ),

          // Filtres horizontaux
          _buildFilterChips(context, ref),

          // Liste des opérations
          Expanded(
            child: historyAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.green),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.red),
                      const SizedBox(height: 12),
                      Text(
                        'Erreur lors du chargement : $err',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.red),
                      ),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        icon: const Icon(Icons.refresh, color: AppColors.blue),
                        label: const Text('Réessayer',
                            style: TextStyle(color: AppColors.blue)),
                        onPressed: () =>
                            ref.read(historyProvider.notifier).refresh(),
                      ),
                    ],
                  ),
                ),
              ),
              data: (state) {
                final list = state.filteredOperations;

                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 64, color: AppColors.grey),
                        const SizedBox(height: 16),
                        Text(
                          state.searchQuery.isNotEmpty
                              ? 'Aucune opération ne correspond à votre recherche.'
                              : 'Aucune opération enregistrée.',
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.green,
                  onRefresh: () =>
                      ref.read(historyProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    itemCount: list.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.grey),
                    itemBuilder: (context, index) {
                      final op = list[index];
                      return _buildOperationTile(context, op);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyProvider).valueOrNull;
    final current = state?.currentFilter ?? HistoryFilter.all;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _filterChip(ref, 'Toutes', HistoryFilter.all, current),
          const SizedBox(width: 8),
          _filterChip(ref, 'Dépôts', HistoryFilter.depot, current),
          const SizedBox(width: 8),
          _filterChip(ref, 'Retraits', HistoryFilter.retrait, current),
          const SizedBox(width: 8),
          _filterChip(ref, 'Virements', HistoryFilter.virement, current),
        ],
      ),
    );
  }

  Widget _filterChip(
    WidgetRef ref,
    String label,
    HistoryFilter filter,
    HistoryFilter current,
  ) {
    final isSelected = filter == current;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.white : AppColors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.blue,
      backgroundColor: AppColors.grey.withOpacity(0.12),
      onSelected: (_) => ref.read(historyProvider.notifier).setFilter(filter),
    );
  }

  Widget _buildOperationTile(BuildContext context, BankOperation op) {
    try {
      final (icon, color, label, sign) = switch (op.type.toUpperCase()) {
        BankOperation.depot => (
            Icons.arrow_downward,
            AppColors.green,
            'Dépôt d\'espèces',
            '+'
          ),
        BankOperation.retrait => (
            Icons.arrow_upward,
            AppColors.red,
            'Retrait d\'espèces',
            '-'
          ),
        BankOperation.virement => (
            Icons.swap_horiz,
            AppColors.blue,
            op.compteDestinationId != null && op.compteDestinationId!.isNotEmpty
                ? 'Virement vers ${op.compteDestinationId}'
                : 'Virement bancaire',
            '-'
          ),
        BankOperation.autorisationCredit => (
            Icons.verified_outlined,
            AppColors.grey,
            'Autorisation de crédit',
            ''
          ),
        _ => (Icons.payment, AppColors.grey, op.type, ''),
      };

      return ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          FormatUtils.formatDateTime(op.dateOperation),
          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),
        trailing: Text(
          '$sign ${FormatUtils.formatBif(op.montant)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        onTap: () => context.push('/operation-detail', extra: op),
      );
    } catch (_) {
      return ListTile(
        title: Text(op.type),
        subtitle: Text('${op.montant.toStringAsFixed(0)} BIF'),
        onTap: () => context.push('/operation-detail', extra: op),
      );
    }
  }
}
