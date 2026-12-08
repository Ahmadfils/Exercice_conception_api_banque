import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';
import '../security/secure_token_storage.dart';
import '../errors/api_exception.dart';

/// Intercepteur Dio qui :
///   1. Attache le JWT CLIENT dans Authorization pour les requêtes protégées.
///   2. Journalise les requêtes sans données sensibles.
///   3. Intercepte les 401 (jeton expiré) et déclenche une déconnexion.
///   4. Transforme les réponses d'erreur en ApiException typées.
class AuthInterceptor extends Interceptor {
  final SecureTokenStorage _storage;
  final Logger _log;
  
  /// Callback déclenché si le JWT expire pendant une session active.
  final void Function()? onUnauthorized;

  AuthInterceptor({
    required SecureTokenStorage storage,
    required Logger log,
    this.onUnauthorized,
  })  : _storage = storage,
        _log = log;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Ne jamais logger les corps contenant 'pin' ou 'secret'
    final isSensitive = _containsSensitiveData(options);

    _log.d(
      '[→] ${options.method} ${options.path}'
      '${isSensitive ? " [corps masqué]" : ""}',
    );

    // Ajouter le JWT CLIENT si disponible
    final token = await _storage.getClientToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Déclarer le canal mobile à l'IA anti-fraude
    options.headers['X-Canal'] = ApiConfig.canalMobile;

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log.d('[←] ${response.statusCode} ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    final path = err.requestOptions.path;

    _log.w('[⚠] $status $path — ${err.message}');

    // Jeton expiré ou révoqué (logout distant)
    if (status == 401) {
      _log.w('[AUTH] Jeton CLIENT invalide ou révoqué — déconnexion.');
      _storage.clearSession();
      onUnauthorized?.call();
    }

    final apiException = ApiException.fromDio(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        error: apiException,
        response: err.response,
        type: err.type,
      ),
    );
  }

  bool _containsSensitiveData(RequestOptions options) {
    if (options.data == null) return false;
    final body = options.data.toString().toLowerCase();
    return body.contains('pin') ||
        body.contains('secret') ||
        body.contains('password');
  }
}
