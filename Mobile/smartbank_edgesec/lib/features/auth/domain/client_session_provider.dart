import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/security/secure_token_storage.dart';
import '../../../core/network/dio_provider.dart';
import '../../../shared/models/bank_models.dart';
import '../data/auth_service.dart';

// ─── État de session ───────────────────────────────────────────

/// État global de la session titulaire
class ClientSessionState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? compteId;
  final String? titulaire;
  final String? errorMessage;
  final ApiFailureType? errorType;

  const ClientSessionState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.compteId,
    this.titulaire,
    this.errorMessage,
    this.errorType,
  });

  ClientSessionState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? compteId,
    String? titulaire,
    String? errorMessage,
    ApiFailureType? errorType,
    bool clearError = false,
  }) {
    return ClientSessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      compteId: compteId ?? this.compteId,
      titulaire: titulaire ?? this.titulaire,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorType: clearError ? null : (errorType ?? this.errorType),
    );
  }

  bool get hasValidToken => isAuthenticated;
  bool get hasError => errorMessage != null;
  bool get isLocked => errorType == ApiFailureType.accountLocked;
  bool get isFraudBlocked => errorType == ApiFailureType.fraudBlocked;
}

// ─── Notifier ─────────────────────────────────────────────────

class ClientSessionNotifier extends AsyncNotifier<ClientSessionState> {
  late ClientAuthService _authService;
  late SecureTokenStorage _storage;

  @override
  Future<ClientSessionState> build() async {
    _authService = ref.read(clientAuthServiceProvider);
    _storage = ref.read(secureStorageProvider);

    // Tenter la restauration de session au démarrage
    final stored = await _storage.loadSession();
    final isValid = await _storage.hasValidSession();

    if (stored != null && isValid) {
      return ClientSessionState(
        isAuthenticated: true,
        compteId: stored.compteId,
        titulaire: stored.titulaire,
      );
    }

    return const ClientSessionState();
  }

  /// Connexion du titulaire avec compteId + PIN
  Future<void> login({
    required String compteId,
    required String pin,
  }) async {
    state = AsyncData(
      state.valueOrNull?.copyWith(isLoading: true, clearError: true) ??
          const ClientSessionState(isLoading: true),
    );

    try {
      final resp = await _authService.loginClient(
        compteId: compteId,
        pin: pin,
      );

      state = AsyncData(ClientSessionState(
        isAuthenticated: true,
        compteId: resp.compteId,
        titulaire: resp.titulaire,
      ));
    } on ApiException catch (e) {
      state = AsyncData(ClientSessionState(
        isAuthenticated: false,
        errorMessage: e.message,
        errorType: e.type,
      ));
    } catch (e) {
      state = AsyncData(ClientSessionState(
        isAuthenticated: false,
        errorMessage: 'Une erreur inattendue s\'est produite.',
        errorType: ApiFailureType.unknown,
      ));
    }
  }

  /// Déconnexion — révoque le JWT côté backend et efface la session locale
  Future<void> logout() async {
    state = AsyncData(
      state.valueOrNull?.copyWith(isLoading: true) ??
          const ClientSessionState(isLoading: true),
    );
    await _authService.logoutClient();
    state = const AsyncData(ClientSessionState());
  }

  /// Efface le message d'erreur affiché
  void clearError() {
    state = AsyncData(
      state.valueOrNull?.copyWith(clearError: true) ??
          const ClientSessionState(),
    );
  }
}

final clientSessionProvider =
    AsyncNotifierProvider<ClientSessionNotifier, ClientSessionState>(
  ClientSessionNotifier.new,
);

/// Fournisseur pratique — vrai si le titulaire est connecté
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref
          .watch(clientSessionProvider)
          .valueOrNull
          ?.isAuthenticated ??
      false;
});

/// Fournisseur du numéro de compte du titulaire connecté
final currentCompteIdProvider = Provider<String?>((ref) {
  return ref.watch(clientSessionProvider).valueOrNull?.compteId;
});
