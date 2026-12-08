import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/api_config.dart';
import '../../../core/config/bff_config.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/security/secure_token_storage.dart';
import '../../../shared/models/bank_models.dart';

// ============================================================
// Services d'authentification — double authentification
// ============================================================

/// Service B2B — obtient le JWT applicatif (type APP).
///
/// SÉCURITÉ : En production, ce service doit être remplacé par un appel
/// au BFF. En développement, les identifiants sont injectés par dart-define.
class ApiConsumerAuthService {
  final Dio _dio;

  ApiConsumerAuthService(this._dio);

  /// Authentifie l'application consommatrice et retourne le JWT APP.
  /// Durée de validité : 10 heures (configurée dans JwtUtil.java).
  Future<AppAuthResponse> authenticate() async {
    if (BffConfig.devClientId.isEmpty || BffConfig.devClientSecret.isEmpty) {
      throw const ApiException(
        message: 'Identifiants B2B non configurés. '
            'Lancez avec --dart-define=BFF_CLIENT_ID=... BFF_CLIENT_SECRET=...',
        type: ApiFailureType.unknown,
      );
    }

    try {
      final response = await _dio.post(
        ApiConfig.authApp,
        data: AppAuthRequest(
          clientId: BffConfig.devClientId,
          clientSecret: BffConfig.devClientSecret,
        ).toJson(),
      );

      if (response.statusCode == 200 && response.data != null) {
        return AppAuthResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
      }
      throw ApiException(
        message: 'Authentification application échouée.',
        type: ApiFailureType.unauthorized,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

/// Service d'authentification titulaire — gère le login/logout/changement de PIN.
class ClientAuthService {
  final Dio _dioBff; // Client sans JWT (pour l'auth initiale)
  final Dio _dioAuthenticated; // Client avec JWT CLIENT
  final SecureTokenStorage _storage;
  
  /// JWT applicatif (APP) obtenu via ApiConsumerAuthService
  String? _appToken;

  ClientAuthService({
    required Dio dioBff,
    required Dio dioAuthenticated,
    required SecureTokenStorage storage,
  })  : _dioBff = dioBff,
        _dioAuthenticated = dioAuthenticated,
        _storage = storage;

  /// Authentifie le titulaire bancaire.
  /// 1. Obtient le JWT APP si nécessaire.
  /// 2. Appelle POST /client/login avec le JWT APP + {compteId, pin}.
  /// 3. Stocke le JWT CLIENT de manière sécurisée.
  /// 4. Détruit le PIN immédiatement.
  ///
  /// Ne jamais passer le PIN au-delà de cette méthode.
  Future<ClientLoginResponse> loginClient({
    required String compteId,
    required String pin,
  }) async {
    // Étape 1 : JWT applicatif
    await _ensureAppToken();

    try {
      final response = await _dioBff.post(
        ApiConfig.loginClient,
        data: ClientLoginRequest(compteId: compteId, pin: pin).toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $_appToken',
          },
        ),
      );

      // Le PIN n'est plus utilisé à partir d'ici — Dart GC le collectera.

      if (response.statusCode == 200 && response.data != null) {
        final loginResp = ClientLoginResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        // Stocker le JWT CLIENT de manière sécurisée
        await _storage.saveClientSession(
          token: loginResp.token,
          compteId: loginResp.compteId,
          titulaire: loginResp.titulaire,
          expiresInSeconds: loginResp.expiresInSeconds,
        );

        return loginResp;
      }

      // Erreur HTTP directe (le statut n'a pas levé d'exception via validateStatus)
      final body = response.data;
      final msg = (body is String && body.isNotEmpty)
          ? body
          : 'Connexion échouée.';

      throw ApiException(
        message: msg,
        type: response.statusCode == 423
            ? ApiFailureType.accountLocked
            : ApiFailureType.unauthorized,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Déconnecte le titulaire — révoque le JWT côté backend.
  Future<void> logoutClient() async {
    try {
      await _dioAuthenticated.post(ApiConfig.logout);
    } catch (_) {
      // Même si l'appel échoue, on efface la session localement
    } finally {
      await _storage.clearSession();
      _appToken = null;
    }
  }

  /// Vérifie si une session valide existe en mémoire sécurisée.
  Future<bool> hasValidSession() => _storage.hasValidSession();

  Future<void> _ensureAppToken() async {
    if (_appToken != null) return;
    // En mode développement, on obtient le token directement
    if (BffConfig.devClientId.isEmpty) {
      throw const ApiException(
        message: 'Configuration BFF manquante. Voir bff_config.dart.',
        type: ApiFailureType.unknown,
      );
    }
    try {
      final authResp = await _dioBff.post(
        ApiConfig.authApp,
        data: AppAuthRequest(
          clientId: BffConfig.devClientId,
          clientSecret: BffConfig.devClientSecret,
        ).toJson(),
      );
      if (authResp.statusCode == 200) {
        final resp =
            AppAuthResponse.fromJson(authResp.data as Map<String, dynamic>);
        _appToken = resp.token;
      } else {
        throw const ApiException(
          message: 'Impossible d\'authentifier l\'application.',
          type: ApiFailureType.unauthorized,
        );
      }
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

// ─── Fournisseurs Riverpod ─────────────────────────────────────

final apiConsumerAuthServiceProvider = Provider<ApiConsumerAuthService>((ref) {
  return ApiConsumerAuthService(ref.read(dioAuthProvider));
});

final clientAuthServiceProvider = Provider<ClientAuthService>((ref) {
  return ClientAuthService(
    dioBff: ref.read(dioAuthProvider),
    dioAuthenticated: ref.read(dioProvider),
    storage: ref.read(secureStorageProvider),
  );
});
