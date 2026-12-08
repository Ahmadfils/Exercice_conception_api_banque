import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../accounts/data/bank_repository.dart';
import '../../auth/domain/client_session_provider.dart';

enum PinChangeStatus { idle, loading, success, error }

class PinChangeState {
  final PinChangeStatus status;
  final String? errorMessage;

  const PinChangeState({
    this.status = PinChangeStatus.idle,
    this.errorMessage,
  });

  bool get isLoading => status == PinChangeStatus.loading;
  bool get isSuccess => status == PinChangeStatus.success;
  bool get hasError => status == PinChangeStatus.error;
}

class PinChangeNotifier extends Notifier<PinChangeState> {
  @override
  PinChangeState build() => const PinChangeState();

  Future<void> changePin({
    required String ancienPin,
    required String nouveauPin,
  }) async {
    state = const PinChangeState(status: PinChangeStatus.loading);
    try {
      final repo = ref.read(bankRepositoryProvider);
      await repo.changePin(
        ancienPin: ancienPin,
        nouveauPin: nouveauPin,
      );

      state = const PinChangeState(status: PinChangeStatus.success);

      // Le backend révoque le JWT après changement de PIN.
      // On déclenche la déconnexion locale pour forcer une réauthentification propre.
      await ref.read(clientSessionProvider.notifier).logout();
    } on ApiException catch (e) {
      state = PinChangeState(
        status: PinChangeStatus.error,
        errorMessage: e.message,
      );
    } catch (e) {
      state = const PinChangeState(
        status: PinChangeStatus.error,
        errorMessage: 'Échec du changement de PIN. Veuillez réessayer.',
      );
    }
  }

  void reset() {
    state = const PinChangeState();
  }
}

final pinChangeProvider =
    NotifierProvider<PinChangeNotifier, PinChangeState>(PinChangeNotifier.new);
