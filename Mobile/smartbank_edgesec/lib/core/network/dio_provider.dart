import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';
import '../security/secure_token_storage.dart';
import '../../features/edge_cloud/domain/edge_cloud_provider.dart';
import 'auth_interceptor.dart';
import 'hybrid_routing_interceptor.dart';

/// Fournit l'intercepteur de routage dynamique Hybride Edge-Cloud
/// (Priorité Edge Burundi avec failover automatique Cloud Render Europe)
final hybridRoutingInterceptorProvider = Provider<HybridRoutingInterceptor>((
  ref,
) {
  final log = ref.read(loggerProvider);
  final edgeNotifier = ref.read(edgeCloudProvider.notifier);

  // Client Dio dédié aux retries automatiques lors d'un failover
  final retryDio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.cloudBaseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => status != null && status < 600,
    ),
  );

  // L'intercepteur de failover partage le stockage pour que le retry ait aussi le JWT
  final storage = ref.read(secureStorageProvider);
  retryDio.interceptors.add(AuthInterceptor(storage: storage, log: log));

  return HybridRoutingInterceptor(
    log: log,
    dio: retryDio,
    onNodeChanged: (isEdge, url) {
      if (isEdge) {
        edgeNotifier.markEdgeActive();
      } else {
        edgeNotifier.markCloudActive(
          reason:
              'Basculement automatique sur Cloud Central Render Europe (Repli)',
        );
      }
    },
  );
});

/// Fournit une instance Dio configurée avec :
///   - Routage Hybride Edge-Cloud (Edge Burundi prioritaire, Render secours)
///   - Timeouts dynamiques adaptés
///   - AuthInterceptor (JWT + canal mobile anti-fraude)
final dioProvider = Provider<Dio>((ref) {
  final storage = ref.read(secureStorageProvider);
  final log = ref.read(loggerProvider);
  final hybridInterceptor = ref.read(hybridRoutingInterceptorProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.edgeConnectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => status != null && status < 600,
    ),
  );

  // 1. Priorité au routage hybride dynamique
  dio.interceptors.add(hybridInterceptor);

  // 2. Gestion de l'authentification et des jetons
  dio.interceptors.add(
    AuthInterceptor(
      storage: storage,
      log: log,
      onUnauthorized: () {
        // La navigation vers la connexion est gérée par le router
        // via l'état de session dans authStateProvider.
      },
    ),
  );

  return dio;
});

/// Fournit le client Dio dédié à l'authentification B2B.
/// Utilise également le routage hybride pour tenter Edge Burundi d'abord, puis Cloud Render.
final dioAuthProvider = Provider<Dio>((ref) {
  final hybridInterceptor = ref.read(hybridRoutingInterceptorProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.edgeConnectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(hybridInterceptor);
  return dio;
});

final secureStorageProvider = Provider<SecureTokenStorage>(
  (_) => SecureTokenStorage(),
);

final loggerProvider = Provider<Logger>(
  (_) => Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      colors: false,
      printEmojis: true,
    ),
    level: Level.debug,
  ),
);
