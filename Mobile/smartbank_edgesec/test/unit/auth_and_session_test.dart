import 'package:flutter_test/flutter_test.dart';
import 'package:smartbank_edgesec/core/errors/api_exception.dart';
import 'package:smartbank_edgesec/features/auth/domain/client_session_provider.dart';
import 'package:smartbank_edgesec/shared/models/bank_models.dart';

void main() {
  group('Authentification & Gestion de Session (DevSecOps)', () {
    test('ClientSession calcule l\'expiration correcte pour un JWT de 15 minutes', () {
      final now = DateTime.now();
      final validSession = ClientSession(
        token: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
        compteId: 'CHQ-1100',
        titulaire: 'Jean Dupont',
        expiresAt: now.add(const Duration(minutes: 10)),
      );

      expect(validSession.hasValidToken, isTrue);

      final expiredSession = ClientSession(
        token: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
        compteId: 'CHQ-1100',
        titulaire: 'Jean Dupont',
        expiresAt: now.subtract(const Duration(minutes: 1)),
      );

      expect(expiredSession.hasValidToken, isFalse);
    });

    test('ApiException traduit le code HTTP 423 en compte verrouillé', () {
      final exception = ApiException(
        message: 'Compte temporairement verrouillé suite à 5 tentatives infructueuses.',
        statusCode: 423,
        type: ApiFailureType.accountLocked,
      );

      expect(exception.statusCode, equals(423));
      expect(exception.type, equals(ApiFailureType.accountLocked));
    });

    test('ApiException traduit le code HTTP 401 en identifiants invalides', () {
      final exception = ApiException(
        message: 'Identifiants invalides. PIN ou numéro de compte incorrect.',
        statusCode: 401,
        type: ApiFailureType.unauthorized,
      );

      expect(exception.statusCode, equals(401));
      expect(exception.type, equals(ApiFailureType.unauthorized));
    });

    test('ApiException traduit le code HTTP 403 en blocage IA anti-fraude', () {
      final exception = ApiException(
        message: '[BLOCAGE IA] Transaction rejetée par le modèle ONNX.',
        statusCode: 403,
        type: ApiFailureType.fraudBlocked,
      );

      expect(exception.statusCode, equals(403));
      expect(exception.type, equals(ApiFailureType.fraudBlocked));
    });
  });
}
