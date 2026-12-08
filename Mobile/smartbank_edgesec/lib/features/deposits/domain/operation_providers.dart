import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../shared/models/bank_models.dart';
import '../../accounts/data/bank_repository.dart';

// ─── État d'opération ─────────────────────────────────────────

enum OperationStatus { idle, loading, success, error }

class OperationState {
  final OperationStatus status;
  final EdgeCloudStatus? result;
  final String? errorMessage;
  final ApiFailureType? errorType;

  const OperationState({
    this.status = OperationStatus.idle,
    this.result,
    this.errorMessage,
    this.errorType,
  });

  bool get isLoading => status == OperationStatus.loading;
  bool get isSuccess => status == OperationStatus.success;
  bool get hasError => status == OperationStatus.error;
  bool get isFraudBlocked => errorType == ApiFailureType.fraudBlocked;

  OperationState copyWith({
    OperationStatus? status,
    EdgeCloudStatus? result,
    String? errorMessage,
    ApiFailureType? errorType,
  }) =>
      OperationState(
        status: status ?? this.status,
        result: result ?? this.result,
        errorMessage: errorMessage ?? this.errorMessage,
        errorType: errorType ?? this.errorType,
      );
}

// ─── Notifier Dépôt ───────────────────────────────────────────

class DepositNotifier extends Notifier<OperationState> {
  @override
  OperationState build() => const OperationState();

  Future<void> deposit(double montant) async {
    state = const OperationState(status: OperationStatus.loading);
    try {
      final repo = ref.read(bankRepositoryProvider);
      final result = await repo.deposit(montant);
      state = OperationState(
        status: OperationStatus.success,
        result: result,
      );
    } on ApiException catch (e) {
      state = OperationState(
        status: OperationStatus.error,
        errorMessage: e.message,
        errorType: e.type,
      );
    }
  }

  void reset() => state = const OperationState();
}

final depositProvider = NotifierProvider<DepositNotifier, OperationState>(
  DepositNotifier.new,
);

// ─── Notifier Retrait ─────────────────────────────────────────

class WithdrawNotifier extends Notifier<OperationState> {
  @override
  OperationState build() => const OperationState();

  Future<void> withdraw(double montant) async {
    state = const OperationState(status: OperationStatus.loading);
    try {
      final repo = ref.read(bankRepositoryProvider);
      final result = await repo.withdraw(montant);
      state = OperationState(
        status: OperationStatus.success,
        result: result,
      );
    } on ApiException catch (e) {
      state = OperationState(
        status: OperationStatus.error,
        errorMessage: e.message,
        errorType: e.type,
      );
    }
  }

  void reset() => state = const OperationState();
}

final withdrawProvider = NotifierProvider<WithdrawNotifier, OperationState>(
  WithdrawNotifier.new,
);

// ─── Notifier Virement ────────────────────────────────────────

class TransferNotifier extends Notifier<OperationState> {
  @override
  OperationState build() => const OperationState();

  Future<void> transfer({
    required String destId,
    required double montant,
  }) async {
    state = const OperationState(status: OperationStatus.loading);
    try {
      final repo = ref.read(bankRepositoryProvider);
      final result = await repo.transfer(destId: destId, montant: montant);
      state = OperationState(
        status: OperationStatus.success,
        result: result,
      );
    } on ApiException catch (e) {
      state = OperationState(
        status: OperationStatus.error,
        errorMessage: e.message,
        errorType: e.type,
      );
    }
  }

  void reset() => state = const OperationState();
}

final transferProvider = NotifierProvider<TransferNotifier, OperationState>(
  TransferNotifier.new,
);
