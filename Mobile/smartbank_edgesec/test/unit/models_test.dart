import 'package:flutter_test/flutter_test.dart';
import 'package:smartbank_edgesec/shared/models/bank_models.dart';

void main() {
  group('Modèles BankModels - Tests DTO Jackson et Sérialisation', () {
    test('BankAccount.fromJson parse correctement les types Java', () {
      final json = {
        'id': 'CHQ-1100',
        'solde': 150000,
        'plafondCredit': 50000,
      };

      final account = BankAccount.fromJson(json);

      expect(account.id, equals('CHQ-1100'));
      expect(account.solde, equals(150000.0));
      expect(account.plafondCredit, equals(50000.0));
      expect(account.soldeTotalDisponible, equals(200000.0));
    });

    test('BankOperation.fromJson gère les timestamps millisecondes et ISO-8601', () {
      final jsonTimestamp = {
        'id': 101,
        'type': 'DEPOT',
        'montant': 25000,
        'dateOperation': 1700000000000,
        'compteSourceId': 'CHQ-1100',
        'compteDestinationId': null,
      };

      final op1 = BankOperation.fromJson(jsonTimestamp);
      expect(op1.id, equals(101));
      expect(op1.type, equals(BankOperation.depot));
      expect(op1.isCredit, isTrue);
      expect(op1.isDebit, isFalse);

      final jsonIso = {
        'id': 102,
        'type': 'VIREMENT',
        'montant': 12000,
        'dateOperation': '2026-10-30T10:00:00Z',
        'compteSourceId': 'CHQ-1100',
        'compteDestinationId': 'CHQ-2200',
      };

      final op2 = BankOperation.fromJson(jsonIso);
      expect(op2.id, equals(102));
      expect(op2.type, equals(BankOperation.virement));
      expect(op2.compteDestinationId, equals('CHQ-2200'));
      expect(op2.isDebit, isTrue);
    });

    test('EdgeCloudStatus analyse correctement les préfixes retournés par le backend', () {
      // 1. Préfixe Edge
      final edge = EdgeCloudStatus.fromApiMessage(
        '[EDGE LOCAL] Opération enregistrée dans la file edge_sync_queue.',
        operationType: 'DEPOT',
        montant: 50000,
      );
      expect(edge.status, equals(EdgeSyncStatus.pending));
      expect(edge.montant, equals(50000));

      // 2. Préfixe Cloud
      final cloud = EdgeCloudStatus.fromApiMessage(
        '[CLOUD CENTRAL] Transaction exécutée avec succès sur Render.',
        operationType: 'VIREMENT',
        montant: 15000,
      );
      expect(cloud.status, equals(EdgeSyncStatus.processedCloud));

      // 3. Préfixe Blocage IA
      final fraud = EdgeCloudStatus.fromApiMessage(
        '[BLOCAGE IA] Transaction suspecte détectée par Random Forest.',
        operationType: 'RETRAIT',
        montant: 100000,
      );
      expect(fraud.status, equals(EdgeSyncStatus.fraudBlocked));
    });

    test('ChangePinRequest ne conserve pas les données sensibles dans les props', () {
      const req = ChangePinRequest(ancienPin: '1234', nouveauPin: '5678');
      expect(req.toJson(), equals({'ancienPin': '1234', 'nouveauPin': '5678'}));
      expect(req.props, isEmpty);
    });
  });
}
