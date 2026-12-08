// ============================================================
// Configuration centrale de l'API SmartBank EdgeSec
// Architecture Hybride Edge-Cloud Distribuée
// ============================================================

/// Mode de routage de l'infrastructure
enum ApiEnvironment {
  /// Mode Hybride (défaut) : Nœud Edge Burundi prioritaire (faible latence)
  /// avec basculement automatique et transparent sur Cloud Central Render Europe
  hybrid,

  /// Forcer Nœud Edge Burundi uniquement
  edge,

  /// Forcer Cloud Central Render uniquement
  cloud,

  /// Émulateur Android (redirection PC hôte 10.0.2.2)
  emulator,
}

abstract final class ApiConfig {
  // ─── Nœuds d'infrastructure ───────────────────────────────────

  /// Nœud Edge Burundi (Local — Port 8089)
  /// PRIORITAIRE pour rapprocher le traitement des utilisateurs au Burundi (Edge Computing).
  /// En production ou agence locale, ce nœud traite les transactions et les place dans edge_sync_queue.
  static const String edgeBaseUrl = String.fromEnvironment(
    'API_EDGE_BASE_URL',
    defaultValue: 'http://10.191.8.149:8089/api/banque',
  );

  /// Cloud Central Render Europe (HTTPS)
  /// Source centrale de vérité et nœud de secours automatique (Failover transparent).
  static const String cloudBaseUrl = String.fromEnvironment(
    'API_CLOUD_BASE_URL',
    defaultValue: 'https://api-banque-expendadeur.onrender.com/api/banque',
  );

  /// URL pour l'émulateur Android (redirection vers le PC hôte 10.0.2.2)
  static const String emulatorBaseUrl = String.fromEnvironment(
    'API_EMULATOR_BASE_URL',
    defaultValue: 'http://10.191.8.149:8089/api/banque',
  );

  // ─── Mode de fonctionnement ───────────────────────────────────

  /// Mode configuré : par défaut HYBRIDE (Edge prioritaire + Cloud repli)
  static ApiEnvironment get activeEnvironment {
    const env = String.fromEnvironment('API_ENV', defaultValue: 'hybrid');
    switch (env.toLowerCase()) {
      case 'edge':
        return ApiEnvironment.edge;
      case 'cloud':
        return ApiEnvironment.cloud;
      case 'emulator':
        return ApiEnvironment.emulator;
      case 'hybrid':
      default:
        return ApiEnvironment.hybrid;
    }
  }

  /// URL initiale de démarrage :
  /// En mode hybride, Edge Burundi est prioritaire au démarrage pour rapprocher les utilisateurs.
  static String get baseUrl {
    switch (activeEnvironment) {
      case ApiEnvironment.cloud:
        return cloudBaseUrl;
      case ApiEnvironment.edge:
        return edgeBaseUrl;
      case ApiEnvironment.emulator:
        return emulatorBaseUrl;
      case ApiEnvironment.hybrid:
        return edgeBaseUrl; // Priorité initiale Edge Burundi
    }
  }

  // ─── Timeouts adaptatifs ──────────────────────────────────────

  /// Timeout court pour le nœud Edge local (Burundi) :
  /// Permet de détecter en ~2.5s si l'Edge est éteint ou hors de portée,
  /// et de basculer instantanément sur le Cloud sans faire attendre l'utilisateur.
  static const Duration edgeConnectTimeout = Duration(milliseconds: 2500);

  /// Timeout généreux pour le Cloud (tolère le démarrage cold-start de Render)
  static const Duration cloudConnectTimeout = Duration(seconds: 30);

  /// Timeout par défaut
  static const Duration connectTimeout = Duration(seconds: 30);

  /// Timeout de réception
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ─── En-têtes ─────────────────────────────────────────────────

  /// Canal déclaré à l'IA anti-fraude
  static const String canalMobile = 'MOBILE';

  // ─── Endpoints (relatifs à baseUrl) ───────────────────────────

  // B2B
  static const String authApp = '/auth';

  // Titulaire
  static const String loginClient = '/client/login';
  static const String me = '/client/me';
  static const String logout = '/client/logout';
  static const String changerPin = '/client/changer-pin';

  // Opérations (JWT titulaire)
  static const String depot = '/depot';
  static const String retrait = '/retrait';
  static const String virement = '/virement';

  // Consultation
  static String compteById(String id) => '/comptes/$id';
  static String historiqueById(String id) => '/comptes/$id/historique';

  // Administration B2B uniquement
  static const String creerCompte = '/comptes';
  static const String credit = '/credit';

  // ─── Remarque sécurité ────────────────────────────────────────
  // Les identifiants B2B (clientId / clientSecret) ne doivent JAMAIS
  // être stockés dans ce fichier ou dans l'application Flutter.
  // Ils doivent résider exclusivement côté Backend For Frontend (BFF).
  // Voir : lib/core/network/bff_auth_service.dart pour les détails.
}
