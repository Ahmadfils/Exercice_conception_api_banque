import 'dart:io';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';

/// Callback pour notifier le changement de nœud actif dans Riverpod sans couplage circulaire.
typedef OnNodeChangedCallback = void Function(bool isEdge, String activeUrl);

/// Intercepteur de routage dynamique Hybride Edge-Cloud :
/// - **Priorité absolue au Nœud Edge Burundi (Local basse latence)** :
///   Rapproche les traitements des utilisateurs locaux au Burundi (Edge Computing).
/// - **Basculement automatique et transparent (Failover)** vers le Cloud Central Render :
///   Si le Nœud Edge est injoignable (timeout, coupure locale, hors de portée), la requête
///   est automatiquement rejouée sur Render Europe sans erreur pour l'utilisateur.
/// - **Mode vice-versa** :
///   Le système peut restaurer Edge dès que la sonde le détecte à nouveau en ligne.
class HybridRoutingInterceptor extends Interceptor {
  final Logger _log;
  final Dio _dio;
  final OnNodeChangedCallback? _onNodeChanged;

  /// URL actuellement active pour les requêtes normales
  String currentActiveUrl;

  /// Indique si le mode hybride est activé (vrai par défaut)
  bool isHybridEnabled;

  HybridRoutingInterceptor({
    required Logger log,
    required Dio dio,
    OnNodeChangedCallback? onNodeChanged,
    String? initialUrl,
    this.isHybridEnabled = true,
  }) : _log = log,
       _dio = dio,
       _onNodeChanged = onNodeChanged,
       currentActiveUrl = initialUrl ?? ApiConfig.edgeBaseUrl;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Si la requête ne force pas explicitement une URL, appliquer le nœud actif
    final forced = options.extra['forced_url'] as String?;
    if (forced != null) {
      options.baseUrl = forced;
    } else {
      options.baseUrl = currentActiveUrl;
    }

    // Appliquer un timeout court pour le nœud Edge local pour réagir vite au failover
    final isEdge =
        options.baseUrl.contains(ApiConfig.edgeBaseUrl) ||
        options.baseUrl.contains(':8089');
    if (isEdge) {
      options.connectTimeout = ApiConfig.edgeConnectTimeout;
    } else {
      options.connectTimeout = ApiConfig.cloudConnectTimeout;
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Si une requête réussit sur Edge, confirmer que Edge est le nœud actif
    final effectiveUrl = response.requestOptions.baseUrl;
    final isEdge =
        effectiveUrl.contains(ApiConfig.edgeBaseUrl) ||
        effectiveUrl.contains(':8089');

    if (isEdge && currentActiveUrl != ApiConfig.edgeBaseUrl) {
      currentActiveUrl = ApiConfig.edgeBaseUrl;
      _onNodeChanged?.call(true, currentActiveUrl);
      _log.i(
        '[HYBRIDE] Trafic routé sur Nœud Edge Burundi (Local prioritaire).',
      );
    }

    return handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Vérifier si le failover automatique hybride doit intervenir
    if (!isHybridEnabled) {
      return handler.next(err);
    }

    final isAlreadyRetried =
        err.requestOptions.extra['hybrid_failover_tried'] == true;
    final isNetworkFailure = _isNetworkFailure(err);
    final currentBaseUrl = err.requestOptions.baseUrl;
    final isEdgeTarget =
        currentBaseUrl.contains(ApiConfig.edgeBaseUrl) ||
        currentBaseUrl.contains(':8089');

    // Cas 1 : Tentative sur Edge ayant échoué à cause du réseau -> Basculement transparent sur Cloud Render
    if (!isAlreadyRetried && isNetworkFailure && isEdgeTarget) {
      _log.w(
        '[HYBRIDE] Nœud Edge Burundi injoignable (${err.type}). '
        'Basculement automatique et transparent vers Cloud Central Render Europe...',
      );

      // Met à jour l'URL active pour les prochaines requêtes
      currentActiveUrl = ApiConfig.cloudBaseUrl;
      _onNodeChanged?.call(false, currentActiveUrl);

      try {
        final fallbackOptions = Options(
          method: err.requestOptions.method,
          headers: err.requestOptions.headers,
          responseType: err.requestOptions.responseType,
          contentType: err.requestOptions.contentType,
          validateStatus: err.requestOptions.validateStatus,
          receiveTimeout: ApiConfig.cloudConnectTimeout,
          sendTimeout: err.requestOptions.sendTimeout,
          extra: {
            ...err.requestOptions.extra,
            'hybrid_failover_tried': true,
            'forced_url': ApiConfig.cloudBaseUrl,
          },
        );

        final path = err.requestOptions.path;
        final fallbackUrl = path.startsWith('http')
            ? path.replaceFirst(ApiConfig.edgeBaseUrl, ApiConfig.cloudBaseUrl)
            : '${ApiConfig.cloudBaseUrl}${path.startsWith('/') ? '' : '/'}$path';

        final retryResponse = await _dio.request(
          fallbackUrl,
          data: err.requestOptions.data,
          queryParameters: err.requestOptions.queryParameters,
          options: fallbackOptions,
        );

        _log.i(
          '[HYBRIDE] Requête sauvée par le Cloud Central Render Europe ! '
          '(Continuité de service assurée).',
        );
        return handler.resolve(retryResponse);
      } catch (cloudErr) {
        _log.e(
          '[HYBRIDE] Échec également sur le Cloud Central Render: $cloudErr',
        );
        if (cloudErr is DioException) {
          return handler.next(cloudErr);
        }
      }
    }

    return handler.next(err);
  }

  /// Détecte si l'erreur provient d'une indisponibilité réseau du serveur
  bool _isNetworkFailure(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.unknown && err.error is SocketException);
  }

  /// Bascule explicitement l'URL active (ex: via la sonde périodique)
  void switchToEdge() {
    currentActiveUrl = ApiConfig.edgeBaseUrl;
    _onNodeChanged?.call(true, currentActiveUrl);
  }

  void switchToCloud() {
    currentActiveUrl = ApiConfig.cloudBaseUrl;
    _onNodeChanged?.call(false, currentActiveUrl);
  }
}
