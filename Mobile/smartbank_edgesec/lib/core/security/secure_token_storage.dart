import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service de stockage sécurisé pour les jetons JWT.
/// Utilise flutter_secure_storage (Keystore Android / Keychain iOS).
///
/// SÉCURITÉ :
/// - Le JWT utilisateur (CLIENT) est stocké ici.
/// - Le JWT applicatif (APP) n'est jamais stocké dans Flutter :
///   il est obtenu via le BFF et transmis de manière transparente.
/// - Le PIN n'est jamais conservé après la requête de connexion.
class SecureTokenStorage {
  static final SecureTokenStorage _instance = SecureTokenStorage._();
  factory SecureTokenStorage() => _instance;
  SecureTokenStorage._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      keyCipherAlgorithm:
          KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    ),
  );

  // ─── Clés de stockage ──────────────────────────────────────────
  static const String _keyClientToken = 'client_jwt_token';
  static const String _keyCompteId = 'compte_id';
  static const String _keyTitulaire = 'titulaire';
  static const String _keyTokenExpiry = 'token_expiry_epoch';

  // ─── JWT titulaire ─────────────────────────────────────────────

  /// Sauvegarde le JWT titulaire et ses métadonnées après connexion.
  Future<void> saveClientSession({
    required String token,
    required String compteId,
    required String titulaire,
    required int expiresInSeconds,
  }) async {
    final expiryEpoch =
        DateTime.now().millisecondsSinceEpoch + (expiresInSeconds * 1000);
    await Future.wait([
      _storage.write(key: _keyClientToken, value: token),
      _storage.write(key: _keyCompteId, value: compteId),
      _storage.write(key: _keyTitulaire, value: titulaire),
      _storage.write(key: _keyTokenExpiry, value: expiryEpoch.toString()),
    ]);
  }

  /// Lit le JWT titulaire en mémoire sécurisée.
  Future<String?> getClientToken() =>
      _storage.read(key: _keyClientToken);

  /// Lit le numéro de compte du titulaire connecté.
  Future<String?> getCompteId() => _storage.read(key: _keyCompteId);

  /// Lit le nom du titulaire connecté.
  Future<String?> getTitulaire() => _storage.read(key: _keyTitulaire);

  /// Vérifie si une session valide existe (jeton non expiré).
  Future<bool> hasValidSession() async {
    final token = await getClientToken();
    if (token == null || token.isEmpty) return false;

    final expiryStr = await _storage.read(key: _keyTokenExpiry);
    if (expiryStr == null) return false;

    final expiry = int.tryParse(expiryStr) ?? 0;
    // Marge de 30 secondes pour éviter les requêtes avec un jeton sur le
    // point d'expirer.
    return DateTime.now().millisecondsSinceEpoch < (expiry - 30000);
  }

  /// Efface toute la session (logout ou expiration).
  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _keyClientToken),
      _storage.delete(key: _keyCompteId),
      _storage.delete(key: _keyTitulaire),
      _storage.delete(key: _keyTokenExpiry),
    ]);
  }

  /// Charge toutes les données de session existantes.
  Future<StoredSession?> loadSession() async {
    final token = await getClientToken();
    if (token == null) return null;
    final compteId = await getCompteId();
    final titulaire = await getTitulaire();
    if (compteId == null || titulaire == null) return null;
    return StoredSession(
      token: token,
      compteId: compteId,
      titulaire: titulaire,
    );
  }
}

/// Données de session stockées localement (sans le PIN).
class StoredSession {
  final String token;
  final String compteId;
  final String titulaire;

  const StoredSession({
    required this.token,
    required this.compteId,
    required this.titulaire,
  });
}
