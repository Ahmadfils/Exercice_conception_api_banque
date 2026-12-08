import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/api_config.dart';

enum EdgeConnectionState { connectedCloud, connectedEdge, offline, checking }

class EdgeCloudInfo {
  final ApiEnvironment environment;
  final String activeUrl;
  final EdgeConnectionState connectionState;
  final bool isEdgeQueueActive;
  final int syncIntervalSeconds;
  final String lastSyncStatus;
  final bool isEdgeOnline;
  final bool isCloudOnline;
  final DateTime? lastCheckTime;

  const EdgeCloudInfo({
    required this.environment,
    required this.activeUrl,
    required this.connectionState,
    this.isEdgeQueueActive = true,
    this.syncIntervalSeconds = 10,
    this.lastSyncStatus = 'Mode Hybride Actif — Nœud Edge Burundi Prioritaire',
    this.isEdgeOnline = true,
    this.isCloudOnline = true,
    this.lastCheckTime,
  });

  bool get isEdgeActive => connectionState == EdgeConnectionState.connectedEdge;

  bool get isCloudActive =>
      connectionState == EdgeConnectionState.connectedCloud;

  EdgeCloudInfo copyWith({
    ApiEnvironment? environment,
    String? activeUrl,
    EdgeConnectionState? connectionState,
    bool? isEdgeQueueActive,
    int? syncIntervalSeconds,
    String? lastSyncStatus,
    bool? isEdgeOnline,
    bool? isCloudOnline,
    DateTime? lastCheckTime,
  }) {
    return EdgeCloudInfo(
      environment: environment ?? this.environment,
      activeUrl: activeUrl ?? this.activeUrl,
      connectionState: connectionState ?? this.connectionState,
      isEdgeQueueActive: isEdgeQueueActive ?? this.isEdgeQueueActive,
      syncIntervalSeconds: syncIntervalSeconds ?? this.syncIntervalSeconds,
      lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
      isEdgeOnline: isEdgeOnline ?? this.isEdgeOnline,
      isCloudOnline: isCloudOnline ?? this.isCloudOnline,
      lastCheckTime: lastCheckTime ?? this.lastCheckTime,
    );
  }
}

class EdgeCloudNotifier extends Notifier<EdgeCloudInfo> {
  Timer? _failbackTimer;
  final Dio _probeDio = Dio(
    BaseOptions(
      validateStatus: (status) =>
          status != null, // Toute réponse HTTP = serveur en vie
    ),
  );

  @override
  EdgeCloudInfo build() {
    // Initialisation : Edge Burundi prioritaire par défaut
    final initialEnv = ApiConfig.activeEnvironment;
    final initialUrl = ApiConfig.baseUrl;

    // Démarre la surveillance réseau et l'auto-découverte
    _initConnectivityListener();
    _startPeriodicEdgeProbe();

    return EdgeCloudInfo(
      environment: initialEnv,
      activeUrl: initialUrl,
      connectionState: initialEnv == ApiEnvironment.cloud
          ? EdgeConnectionState.connectedCloud
          : EdgeConnectionState.connectedEdge,
      lastCheckTime: DateTime.now(),
    );
  }

  void _initConnectivityListener() {
    Connectivity().onConnectivityChanged.listen((results) {
      if (results.contains(ConnectivityResult.none)) {
        state = state.copyWith(connectionState: EdgeConnectionState.offline);
      } else {
        // Dès qu'on récupère du réseau, sonder les nœuds
        probeNodes();
      }
    });
  }

  /// Démarre la sonde périodique pour le vice-versa :
  /// Si l'app est sur Cloud (suite à un failover ou coupure locale), elle teste
  /// régulièrement si le Nœud Edge Burundi redevient joignable pour lui redonner la priorité.
  void _startPeriodicEdgeProbe() {
    _failbackTimer?.cancel();
    _failbackTimer = Timer.periodic(const Duration(seconds: 25), (_) async {
      // Si nous sommes actuellement sur Cloud ou Hors-Ligne, tester si l'Edge est de retour
      if (state.environment == ApiEnvironment.hybrid &&
          state.connectionState != EdgeConnectionState.connectedEdge) {
        await _probeEdgeNode();
      }
    });
  }

  /// Notifié par l'intercepteur Dio quand une requête a réussi sur Edge
  void markEdgeActive() {
    if (state.connectionState != EdgeConnectionState.connectedEdge ||
        state.activeUrl != ApiConfig.edgeBaseUrl) {
      state = state.copyWith(
        activeUrl: ApiConfig.edgeBaseUrl,
        connectionState: EdgeConnectionState.connectedEdge,
        isEdgeOnline: true,
        lastSyncStatus: 'Connecté au Nœud Edge Burundi (Local prioritaire)',
        lastCheckTime: DateTime.now(),
      );
    }
  }

  /// Notifié par l'intercepteur Dio quand le failover automatique bascule sur Cloud
  void markCloudActive({String? reason}) {
    if (state.connectionState != EdgeConnectionState.connectedCloud ||
        state.activeUrl != ApiConfig.cloudBaseUrl) {
      state = state.copyWith(
        activeUrl: ApiConfig.cloudBaseUrl,
        connectionState: EdgeConnectionState.connectedCloud,
        isCloudOnline: true,
        lastSyncStatus:
            reason ??
            'Basculement automatique sur Cloud Central Render Europe (Repli)',
        lastCheckTime: DateTime.now(),
      );
    }
  }

  /// Sonde rapide du Nœud Edge Burundi (timeout 2s)
  Future<bool> _probeEdgeNode() async {
    try {
      final res = await _probeDio.get(
        '${ApiConfig.edgeBaseUrl}/auth',
        options: Options(
          connectTimeout: const Duration(seconds: 2),
          sendTimeout: const Duration(seconds: 2),
          receiveTimeout: const Duration(seconds: 2),
        ),
      );
      // N'importe quelle réponse HTTP (même 405 ou 401) prouve que Spring Boot est joignable
      if (res.statusCode != null && res.statusCode! > 0) {
        markEdgeActive();
        return true;
      }
    } catch (_) {
      // Injoignable
    }
    return false;
  }

  /// Sonde complète des deux nœuds en simultané (pour l'écran de statut ou au lancement)
  Future<void> probeNodes() async {
    state = state.copyWith(connectionState: EdgeConnectionState.checking);

    bool edgeOk = false;
    bool cloudOk = false;

    await Future.wait([
      // 1. Sonde Edge Burundi (prioritaire)
      () async {
        try {
          final res = await _probeDio.get(
            '${ApiConfig.edgeBaseUrl}/auth',
            options: Options(
              connectTimeout: ApiConfig.edgeConnectTimeout,
              sendTimeout: ApiConfig.edgeConnectTimeout,
              receiveTimeout: ApiConfig.edgeConnectTimeout,
            ),
          );
          edgeOk = res.statusCode != null;
        } catch (_) {
          edgeOk = false;
        }
      }(),
      // 2. Sonde Cloud Central Render
      () async {
        try {
          final res = await _probeDio.get(
            '${ApiConfig.cloudBaseUrl}/auth',
            options: Options(
              connectTimeout: const Duration(seconds: 5),
              sendTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 5),
            ),
          );
          cloudOk = res.statusCode != null;
        } catch (_) {
          cloudOk = false;
        }
      }(),
    ]);

    if (edgeOk) {
      // Priorité absolue à l'Edge
      state = state.copyWith(
        activeUrl: ApiConfig.edgeBaseUrl,
        connectionState: EdgeConnectionState.connectedEdge,
        isEdgeOnline: true,
        isCloudOnline: cloudOk,
        lastSyncStatus:
            'Nœud Edge Burundi joignable — Traitement local prioritaire',
        lastCheckTime: DateTime.now(),
      );
    } else if (cloudOk) {
      // Repli sur le Cloud
      state = state.copyWith(
        activeUrl: ApiConfig.cloudBaseUrl,
        connectionState: EdgeConnectionState.connectedCloud,
        isEdgeOnline: false,
        isCloudOnline: true,
        lastSyncStatus:
            'Nœud Edge injoignable — Trafic routé sur Cloud Central Render',
        lastCheckTime: DateTime.now(),
      );
    } else {
      // Aucun nœud disponible
      state = state.copyWith(
        connectionState: EdgeConnectionState.offline,
        isEdgeOnline: false,
        isCloudOnline: false,
        lastSyncStatus: 'Aucune connectivité (Edge et Cloud indisponibles)',
        lastCheckTime: DateTime.now(),
      );
    }
  }

  /// Permet de basculer manuellement le mode (Hybride, Forcer Edge, Forcer Cloud, Émulateur)
  void switchEnvironment(ApiEnvironment env, {String? customUrl}) {
    String url =
        customUrl ??
        switch (env) {
          ApiEnvironment.hybrid => ApiConfig.edgeBaseUrl,
          ApiEnvironment.edge => ApiConfig.edgeBaseUrl,
          ApiEnvironment.cloud => ApiConfig.cloudBaseUrl,
          ApiEnvironment.emulator => ApiConfig.emulatorBaseUrl,
        };

    state = state.copyWith(
      environment: env,
      activeUrl: url,
      connectionState: env == ApiEnvironment.cloud
          ? EdgeConnectionState.connectedCloud
          : EdgeConnectionState.connectedEdge,
      lastSyncStatus: env == ApiEnvironment.hybrid
          ? 'Mode Hybride Actif (Priorité Edge Burundi + Repli Cloud Render)'
          : 'Mode forcé : ${env.name}',
    );

    if (env == ApiEnvironment.hybrid) {
      probeNodes();
    }
  }
}

final edgeCloudProvider = NotifierProvider<EdgeCloudNotifier, EdgeCloudInfo>(
  EdgeCloudNotifier.new,
);
