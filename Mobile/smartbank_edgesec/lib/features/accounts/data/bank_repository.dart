import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/api_config.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../../shared/models/bank_models.dart';

/// Dépôt de données bancaires — toutes les requêtes API relatives
/// aux comptes, opérations (dépôt, retrait, virement) et historique.
class BankRepository {
  final Dio _dio;

  BankRepository(this._dio);

  // ─── Profil ──────────────────────────────────────────────────

  /// GET /client/me — profil + compte du titulaire connecté
  Future<({ClientProfile profile, BankAccount account})> getMe() async {
    try {
      final resp = await _dio.get(ApiConfig.me);
      _assertOk(resp);

      final data = resp.data as Map<String, dynamic>;
      final profile = ClientProfile.fromJson(data);
      final comptes = data['comptes'] as List<dynamic>;
      final account = BankAccount.fromJson(
        comptes.first as Map<String, dynamic>,
      );
      return (profile: profile, account: account);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ─── Consultation ─────────────────────────────────────────────

  /// GET /comptes/{id} — consultation du solde du compte
  Future<BankAccount> getAccount(String id) async {
    try {
      final resp = await _dio.get(ApiConfig.compteById(id));
      _assertOk(resp);
      return BankAccount.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// GET /comptes/{id}/historique — historique des opérations
  Future<List<BankOperation>> getHistory(String id) async {
    try {
      final resp = await _dio.get(ApiConfig.historiqueById(id));
      _assertOk(resp);
      final list = resp.data as List<dynamic>;
      return list
          .map((e) => BankOperation.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.dateOperation.compareTo(a.dateOperation));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ─── Opérations ───────────────────────────────────────────────

  /// POST /depot — dépôt sur le compte du titulaire connecté
  Future<EdgeCloudStatus> deposit(double montant) async {
    return _executeOperation(
      path: ApiConfig.depot,
      body: AmountRequest(montant: montant).toJson(),
      operationType: BankOperation.depot,
      montant: montant,
    );
  }

  /// POST /retrait — retrait sur le compte du titulaire connecté
  Future<EdgeCloudStatus> withdraw(double montant) async {
    return _executeOperation(
      path: ApiConfig.retrait,
      body: AmountRequest(montant: montant).toJson(),
      operationType: BankOperation.retrait,
      montant: montant,
    );
  }

  /// POST /virement — virement vers un compte destinataire
  Future<EdgeCloudStatus> transfer({
    required String destId,
    required double montant,
  }) async {
    return _executeOperation(
      path: ApiConfig.virement,
      body: TransferRequest(destId: destId, montant: montant).toJson(),
      operationType: BankOperation.virement,
      montant: montant,
    );
  }

  Future<EdgeCloudStatus> _executeOperation({
    required String path,
    required Map<String, dynamic> body,
    required String operationType,
    required double montant,
  }) async {
    try {
      // Forcer la réponse en String brut (le backend retourne du texte plain)
      final resp = await _dio.post(
        path,
        data: body,
        options: Options(responseType: ResponseType.plain),
      );

      // Le backend retourne 200 avec un message texte pour toutes les opérations
      if (resp.statusCode == 200) {
        final message = resp.data?.toString() ?? '';

        // Vérifie si le texte contient un blocage IA malgré le code 200
        if (message.startsWith('[BLOCAGE IA]')) {
          throw ApiException(
            message: message,
            type: ApiFailureType.fraudBlocked,
            statusCode: 200,
          );
        }

        return EdgeCloudStatus.fromApiMessage(
          message,
          operationType: operationType,
          montant: montant,
        );
      }

      // 403 = blocage IA (message commence par "[BLOCAGE IA]")
      if (resp.statusCode == 403) {
        final msg = resp.data?.toString() ?? '[BLOCAGE IA] Opération refusée.';
        throw ApiException(
          message: msg,
          type: ApiFailureType.fraudBlocked,
          statusCode: 403,
        );
      }

      final msg = resp.data?.toString() ?? 'Erreur inconnue (code ${resp.statusCode})';
      throw ApiException(
        message: msg,
        type: ApiFailureType.badRequest,
        statusCode: resp.statusCode,
      );
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ─── Changement de PIN ────────────────────────────────────────

  /// POST /client/changer-pin
  /// Après succès, la session est révoquée côté backend → l'intercepteur
  /// Auth détectera le 401 et déclenchera la déconnexion locale.
  Future<void> changePin({
    required String ancienPin,
    required String nouveauPin,
  }) async {
    try {
      final resp = await _dio.post(
        ApiConfig.changerPin,
        data: ChangePinRequest(
          ancienPin: ancienPin,
          nouveauPin: nouveauPin,
        ).toJson(),
        options: Options(responseType: ResponseType.plain),
      );

      if (resp.statusCode != 200) {
        final msg = resp.data?.toString() ?? 'Changement de PIN échoué.';
        throw ApiException(
          message: msg,
          type: ApiFailureType.badRequest,
          statusCode: resp.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ─── Déconnexion ─────────────────────────────────────────────

  /// POST /client/logout
  Future<void> logout() async {
    try {
      await _dio.post(
        ApiConfig.logout,
        options: Options(responseType: ResponseType.plain),
      );
    } on DioException catch (e) {
      // On ignore les erreurs réseau au logout — l'expiration JWT se chargera
      // de la révocation côté backend.
      if (e.type != DioExceptionType.connectionError) {
        throw ApiException.fromDio(e);
      }
    }
  }

  // ─── Administration B2B ───────────────────────────────────────

  /// POST /comptes — création de compte (JWT APP uniquement)
  /// Ce endpoint est protégé côté backend (isAuthenticated + !ROLE_TITULAIRE)
  Future<BankAccount> createAccount({
    required String id,
    required String titulaire,
    required double solde,
    required double plafondCredit,
    required String pin,
  }) async {
    try {
      final resp = await _dio.post(
        ApiConfig.creerCompte,
        data: {
          'id': id,
          'titulaire': titulaire,
          'solde': solde,
          'plafondCredit': plafondCredit,
          'pin': pin,
        },
      );
      if (resp.statusCode == 201 && resp.data != null) {
        return BankAccount.fromJson(resp.data as Map<String, dynamic>);
      }
      throw ApiException(
        message: resp.data?.toString() ?? 'Création échouée.',
        type: ApiFailureType.badRequest,
        statusCode: resp.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ─── Utilitaire ───────────────────────────────────────────────

  void _assertOk(Response response) {
    if (response.statusCode == null || response.statusCode! >= 400) {
      final msg = response.data is String
          ? response.data as String
          : 'Erreur ${response.statusCode}';
      throw ApiException(
        message: msg,
        type: ApiFailureType.serverError,
        statusCode: response.statusCode,
      );
    }
  }
}

final bankRepositoryProvider = Provider<BankRepository>((ref) {
  return BankRepository(ref.read(dioProvider));
});
