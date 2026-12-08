import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../shared/models/bank_models.dart';
import '../data/bank_repository.dart';
import '../../auth/domain/client_session_provider.dart';

// ─── État du compte ────────────────────────────────────────────

class AccountState {
  final bool isLoading;
  final BankAccount? account;
  final ClientProfile? profile;
  final String? errorMessage;
  final ApiFailureType? errorType;

  const AccountState({
    this.isLoading = false,
    this.account,
    this.profile,
    this.errorMessage,
    this.errorType,
  });

  AccountState copyWith({
    bool? isLoading,
    BankAccount? account,
    ClientProfile? profile,
    String? errorMessage,
    ApiFailureType? errorType,
    bool clearError = false,
  }) =>
      AccountState(
        isLoading: isLoading ?? this.isLoading,
        account: account ?? this.account,
        profile: profile ?? this.profile,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        errorType: clearError ? null : (errorType ?? this.errorType),
      );

  bool get hasError => errorMessage != null;
  bool get hasData => account != null;
}

// ─── Notifier ─────────────────────────────────────────────────

class AccountNotifier extends AsyncNotifier<AccountState> {
  @override
  Future<AccountState> build() async {
    return await _fetchProfile();
  }

  Future<AccountState> _fetchProfile() async {
    final repo = ref.read(bankRepositoryProvider);
    try {
      final data = await repo.getMe();
      return AccountState(
        account: data.account,
        profile: data.profile,
      );
    } on ApiException catch (e) {
      return AccountState(
        errorMessage: e.message,
        errorType: e.type,
      );
    }
  }

  Future<void> refresh() async {
    state = AsyncData(state.valueOrNull?.copyWith(isLoading: true) ??
        const AccountState(isLoading: true));
    final newState = await _fetchProfile();
    state = AsyncData(newState);
    final id = newState.account?.id ?? newState.profile?.compteId;
    if (id != null) {
      ref.invalidate(historyProvider(id));
    }
  }

  Future<void> refreshAccount() async {
    final current = state.valueOrNull;
    final compteId = current?.profile?.compteId ?? current?.account?.id;
    if (compteId == null) return;

    state = AsyncData(current!.copyWith(isLoading: true));
    try {
      final repo = ref.read(bankRepositoryProvider);
      final account =
          await repo.getAccount(compteId);
      state = AsyncData(current.copyWith(
        account: account,
        isLoading: false,
        clearError: true,
      ));
      ref.invalidate(historyProvider(compteId));
    } on ApiException catch (e) {
      state = AsyncData(current.copyWith(
        isLoading: false,
        errorMessage: e.message,
        errorType: e.type,
      ));
    }
  }
}

final accountProvider =
    AsyncNotifierProvider<AccountNotifier, AccountState>(
  AccountNotifier.new,
);

// ─── Provider pour l'historique (invalidable après opération) ──

/// Provider famille paramétré par compteId.
/// Utilise ref.watch pour être réactif aux invalidations Riverpod.
/// Appelé par le dashboard (activité récente) et l'écran Historique.
final historyProvider =
    FutureProvider.family<List<BankOperation>, String>(
  (ref, compteId) async {
    // ref.watch rend ce provider réactif : si bankRepositoryProvider change, ce provider se recharge
    final repo = ref.watch(bankRepositoryProvider);
    return repo.getHistory(compteId);
  },
);
