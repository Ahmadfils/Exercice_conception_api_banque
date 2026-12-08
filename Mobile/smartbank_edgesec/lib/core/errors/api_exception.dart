import 'package:dio/dio.dart';

/// Exception typée représentant une erreur API.
/// Traduit les codes HTTP du backend Spring Boot en états compréhensibles.
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final ApiFailureType type;

  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
  });

  /// Fabrique depuis une DioException.
  factory ApiException.fromDio(DioException err) {
    final status = err.response?.statusCode;
    final body = err.response?.data;

    // Extraire le message d'erreur du corps de réponse Spring Boot
    String message = _extractMessage(body, err.message ?? 'Erreur réseau');

    ApiFailureType type;
    switch (status) {
      case 400:
        type = ApiFailureType.badRequest;
        break;
      case 401:
        type = ApiFailureType.unauthorized;
        message = message.isNotEmpty
            ? message
            : 'Identifiants invalides.';
        break;
      case 403:
        // Peut indiquer un blocage IA (message commence par "[BLOCAGE IA]")
        if (message.startsWith('[BLOCAGE IA]')) {
          type = ApiFailureType.fraudBlocked;
        } else {
          type = ApiFailureType.forbidden;
        }
        break;
      case 404:
        type = ApiFailureType.notFound;
        break;
      case 409:
        type = ApiFailureType.conflict;
        break;
      case 423:
        type = ApiFailureType.accountLocked;
        message = 'Compte temporairement verrouillé. Réessayez dans 15 minutes.';
        break;
      case 429:
        type = ApiFailureType.tooManyRequests;
        message = 'Trop de requêtes. Veuillez patienter.';
        break;
      case 500:
      case 502:
      case 503:
        type = ApiFailureType.serverError;
        message = 'Erreur serveur. Veuillez réessayer.';
        break;
      default:
        if (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            err.type == DioExceptionType.sendTimeout) {
          type = ApiFailureType.timeout;
          message = 'Le serveur ne répond pas. Vérifiez votre connexion.';
        } else if (err.type == DioExceptionType.connectionError) {
          type = ApiFailureType.networkError;
          message = 'Aucune connexion au serveur. Vérifiez votre réseau.';
        } else {
          type = ApiFailureType.unknown;
          message = 'Une erreur inattendue s\'est produite.';
        }
    }

    return ApiException(
      statusCode: status,
      message: message,
      type: type,
    );
  }

  static String _extractMessage(dynamic body, String fallback) {
    if (body == null) return fallback;
    if (body is String && body.isNotEmpty) return body;
    if (body is Map) {
      // Spring Boot retourne parfois {"message": "..."}
      final msg = body['message'] ?? body['error'] ?? body['detail'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return fallback;
  }

  @override
  String toString() => 'ApiException[$statusCode]: $message';
}

/// Types d'échec API correspondant aux codes HTTP du backend
enum ApiFailureType {
  /// 400 — Données invalides (montant négatif, PIN mal formaté…)
  badRequest,

  /// 401 — Jeton absent, expiré ou identifiants incorrects
  unauthorized,

  /// 403 — Accès refusé (mauvais rôle ou blocage IA anti-fraude)
  forbidden,

  /// 403 spécifique — Opération bloquée par le modèle Random Forest
  fraudBlocked,

  /// 404 — Compte ou ressource inexistant
  notFound,

  /// 409 — Conflit (compte déjà existant)
  conflict,

  /// 423 — Compte verrouillé (5 tentatives échouées → 15 min)
  accountLocked,

  /// 429 — Trop de requêtes
  tooManyRequests,

  /// 5xx — Erreur interne du serveur
  serverError,

  /// Timeout réseau
  timeout,

  /// Pas de connexion
  networkError,

  /// Erreur non classifiée
  unknown,
}
