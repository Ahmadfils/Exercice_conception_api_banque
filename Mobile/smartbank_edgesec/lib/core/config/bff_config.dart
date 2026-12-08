// ============================================================
// Backend For Frontend (BFF) — Architecture de sécurité
// ============================================================
//
// PROBLÈME D'ARCHITECTURE B2B :
// ─────────────────────────────
// Le endpoint POST /api/banque/client/login exige un JWT applicatif
// (type APP) dans l'en-tête Authorization. Ce JWT est obtenu via
// POST /api/banque/auth avec {clientId, clientSecret}.
//
// Le clientSecret B2B est CONFIDENTIEL. Il ne peut pas être stocké
// dans une application mobile Flutter car :
//   1. L'APK est extractable et décompilable.
//   2. L'obfuscation ne garantit pas la confidentialité.
//   3. Les clés en dur violent les bonnes pratiques DevSecOps.
//
// SOLUTION RECOMMANDÉE — BFF (Backend For Frontend) :
// ────────────────────────────────────────────────────
// Un service intermédiaire léger (Node.js / Python FastAPI / Spring Boot)
// exposé sur HTTPS conserve le clientId et clientSecret côté serveur.
//
// Contrat minimal du BFF :
//
//   POST /bff/client/login
//   Body: { "compteId": "CHQ-1100", "pin": "1234" }
//   ─ Le BFF s'authentifie auprès de Spring Boot avec ses propres
//     identifiants B2B stockés en variable d'environnement.
//   ─ Il relaye ensuite /api/banque/client/login.
//   ─ Il retourne le JWT CLIENT à l'application Flutter.
//   Response: { "token": "...", "compteId": "...", "titulaire": "...",
//               "expiresInSeconds": 900 }
//
//   POST /bff/client/logout
//   POST /bff/client/changer-pin
//   POST /bff/depot
//   POST /bff/retrait
//   POST /bff/virement
//   GET  /bff/client/me
//   GET  /bff/comptes/{id}
//   GET  /bff/comptes/{id}/historique
//
// Le BFF transmet le JWT CLIENT fourni par Flutter dans Authorization
// pour les opérations protégées par ROLE_TITULAIRE.
//
// ÉTAT ACTUEL DU PROJET :
// ───────────────────────
// Le BFF n'est pas encore implémenté. En attendant, cette application
// Flutter utilise un mode de fonctionnement dégradé documenté :
//
//   MODE DÉGRADÉ — À NE PAS UTILISER EN PRODUCTION :
//   Le clientId et clientSecret sont lus depuis des variables
//   d'environnement injectées au moment du build (--dart-define).
//   Cette approche est acceptable uniquement pour le développement local.
//
//   flutter run --dart-define=BFF_CLIENT_ID=monApp \
//               --dart-define=BFF_CLIENT_SECRET=monSecret
//
// DÉPENDANCE BLOQUANTE POUR LA PRODUCTION :
// ─────────────────────────────────────────
// Déployer le BFF avant toute mise en production.
// Mettre à jour BffConfig.bffBaseUrl pour pointer vers ce BFF.
// Retirer les dart-define de la configuration CI/CD de production.

abstract final class BffConfig {
  /// URL du BFF en production.
  /// Remplacer par l'URL réelle du BFF une fois déployé.
  static const String bffBaseUrl = 'https://bff.smartbank-edgesec.example.com';

  /// En développement : utilise directement le backend Spring Boot.
  /// AVERTISSEMENT : nécessite les identifiants B2B côté Flutter.
  static const bool useDevelopmentMode = true;

  // ─── Identifiants B2B (uniquement en développement) ───────────
  // Ces identifiants B2B correspondent à l'enregistrement dans la table MySQL `applications_consommatrices`.
  // Ils permettent à l'application mobile d'obtenir le JWT applicatif (B2B) auprès de Spring Boot.
  static const String devClientId = String.fromEnvironment(
    'BFF_CLIENT_ID',
    defaultValue: String.fromEnvironment(
      'B2B_CLIENT_ID',
      defaultValue: 'SMARTBANK_MOBILE_CLIENT',
    ),
  );
  static const String devClientSecret = String.fromEnvironment(
    'BFF_CLIENT_SECRET',
    defaultValue: String.fromEnvironment(
      'B2B_CLIENT_SECRET',
      defaultValue: 'SmartBank2026!',
    ),
  );
}
