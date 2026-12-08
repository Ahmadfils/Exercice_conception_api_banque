import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../shared/models/bank_models.dart';
import '../../accounts/data/bank_repository.dart';
import '../../auth/domain/client_session_provider.dart';

enum HistoryFilter {
  all,
  depot,
  retrait,
  virement,
}

class HistoryState {
  final bool isLoading;
  final List<BankOperation> operations;
  final HistoryFilter currentFilter;
  final String searchQuery;
  final String? errorMessage;

  const HistoryState({
    this.isLoading = false,
    this.operations = const [],
    this.currentFilter = HistoryFilter.all,
    this.searchQuery = '',
    this.errorMessage,
  });

  List<BankOperation> get filteredOperations {
    return operations.where((op) {
      // Filtre par type
      final matchesType = switch (currentFilter) {
        HistoryFilter.all => true,
        HistoryFilter.depot => op.type == BankOperation.depot,
        HistoryFilter.retrait => op.type == BankOperation.retrait,
        HistoryFilter.virement => op.type == BankOperation.virement,
      };

      if (!matchesType) return false;

      // Filtre par recherche texte (montant ou id de compte)
      if (searchQuery.trim().isEmpty) return true;
      final q = searchQuery.toLowerCase().trim();
      final amountStr = op.montant.toStringAsFixed(0);
      final source = op.compteSourceId.toLowerCase();
      final dest = op.compteDestinationId?.toLowerCase() ?? '';
      final type = op.type.toLowerCase();

      return amountStr.contains(q) ||
          source.contains(q) ||
          dest.contains(q) ||
          type.contains(q);
    }).toList();
  }

  HistoryState copyWith({
    bool? isLoading,
    List<BankOperation>? operations,
    HistoryFilter? currentFilter,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HistoryState(
      isLoading: isLoading ?? this.isLoading,
      operations: operations ?? this.operations,
      currentFilter: currentFilter ?? this.currentFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HistoryNotifier extends AsyncNotifier<HistoryState> {
  @override
  Future<HistoryState> build() async {
    return await _fetchHistory();
  }

  Future<HistoryState> _fetchHistory() async {
    final session = ref.watch(clientSessionProvider).valueOrNull;
    final compteId = session?.compteId;

    if (compteId == null) {
      return const HistoryState(
        errorMessage: 'Identifiant de compte non disponible.',
      );
    }

    try {
      final repo = ref.read(bankRepositoryProvider);
      final ops = await repo.getHistory(compteId);
      // Tri par date décroissante
      ops.sort((a, b) => b.dateOperation.compareTo(a.dateOperation));
      return HistoryState(operations: ops);
    } on ApiException catch (e) {
      return HistoryState(errorMessage: e.message);
    } catch (e) {
      return HistoryState(
        errorMessage: 'Impossible de charger l\'historique des opérations.',
      );
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetchHistory());
  }

  void setFilter(HistoryFilter filter) {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(currentFilter: filter));
    }
  }

  void setSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(searchQuery: query));
    }
  }
}

final historyProvider =
    AsyncNotifierProvider<HistoryNotifier, HistoryState>(HistoryNotifier.new);
