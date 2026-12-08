// ============================================================
// Modeles Dart - conformes aux DTOs du backend Spring Boot
// Analyses depuis BanqueController.java, Compte.java, Operation.java
// ============================================================

import 'package:equatable/equatable.dart';

// --- Authentification B2B -------------------------------------

/// Corps de POST /api/banque/auth
/// SECURITE : ne jamais coder clientSecret en dur dans Flutter.
/// En production, ce DTO est envoye par le BFF, pas par Flutter.
class AppAuthRequest extends Equatable {
  final String clientId;
  final String clientSecret;

  const AppAuthRequest({
    required this.clientId,
    required this.clientSecret,
  });

  Map<String, dynamic> toJson() => {
        'clientId': clientId,
        'clientSecret': clientSecret,
      };

  @override
  List<Object?> get props => [clientId];
}

/// Reponse de POST /api/banque/auth
class AppAuthResponse extends Equatable {
  final String token;
  final String routingZone;

  const AppAuthResponse({
    required this.token,
    required this.routingZone,
  });

  factory AppAuthResponse.fromJson(Map<String, dynamic> json) =>
      AppAuthResponse(
        token: json['token'] as String,
        routingZone:
            json['routingZone'] as String? ?? 'CLOUD_CENTRAL_RENDER_EUROPE',
      );

  @override
  List<Object?> get props => [token, routingZone];
}

// --- Authentification titulaire -------------------------------

/// Corps de POST /api/banque/client/login
/// Le PIN est envoye en HTTPS uniquement et supprime apres la requete.
class ClientLoginRequest extends Equatable {
  final String compteId;
  final String pin;

  const ClientLoginRequest({
    required this.compteId,
    required this.pin,
  });

  Map<String, dynamic> toJson() => {
        'compteId': compteId,
        'pin': pin,
      };

  @override
  List<Object?> get props => [compteId]; // Ne pas inclure le PIN dans les props
}

/// Reponse de POST /api/banque/client/login
/// Correspond a ClientLoginResponse.java
class ClientLoginResponse extends Equatable {
  final String token;
  final String tokenType;
  final int expiresInSeconds;
  final String compteId;
  final String titulaire;

  const ClientLoginResponse({
    required this.token,
    required this.tokenType,
    required this.expiresInSeconds,
    required this.compteId,
    required this.titulaire,
  });

  factory ClientLoginResponse.fromJson(Map<String, dynamic> json) =>
      ClientLoginResponse(
        token: json['token'] as String,
        tokenType: json['tokenType'] as String? ?? 'Bearer',
        expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 900,
        compteId: json['compteId'] as String,
        titulaire: json['titulaire'] as String,
      );

  @override
  List<Object?> get props => [compteId, expiresInSeconds];
}

// --- Profil -----------------------------------------------------

/// Reponse de GET /api/banque/client/me
/// Le backend retourne {"profil": {...}, "comptes": [...]}
class ClientProfile extends Equatable {
  final String titulaire;
  final String compteId;

  const ClientProfile({
    required this.titulaire,
    required this.compteId,
  });

  factory ClientProfile.fromJson(Map<String, dynamic> json) {
    final profil = json['profil'] as Map<String, dynamic>;
    return ClientProfile(
      titulaire: profil['titulaire'] as String,
      compteId: profil['compteId'] as String,
    );
  }

  @override
  List<Object?> get props => [compteId, titulaire];
}

// --- Compte bancaire ------------------------------------------

/// Correspond a Compte.java - sans codeSecret (annote @JsonIgnore cote Java)
/// Utilise pour les reponses de /client/me et /comptes/{id}
class BankAccount extends Equatable {
  final String id;
  final String? titulaire; // Absent dans la liste de /client/me
  final double solde;
  final double plafondCredit;

  const BankAccount({
    required this.id,
    this.titulaire,
    required this.solde,
    required this.plafondCredit,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) => BankAccount(
        id: json['id'] as String,
        titulaire: json['titulaire'] as String?,
        solde: (json['solde'] as num).toDouble(),
        plafondCredit: (json['plafondCredit'] as num).toDouble(),
      );

  /// Solde disponible total (solde + credit accorde)
  double get soldeDisponible => solde + plafondCredit;
  double get soldeTotalDisponible => soldeDisponible;

  /// Vrai si le solde est negatif (decouvert)
  bool get enDecouvert => solde < 0;

  @override
  List<Object?> get props => [id, solde, plafondCredit];
}

// --- Operation bancaire ---------------------------------------

/// Correspond a Operation.java
class BankOperation extends Equatable {
  final int id;
  final String type; // DEPOT, RETRAIT, VIREMENT, AUTORISATION_CREDIT
  final double montant;
  final DateTime dateOperation;
  final String compteSourceId;
  final String? compteDestinationId;

  const BankOperation({
    required this.id,
    required this.type,
    required this.montant,
    required this.dateOperation,
    required this.compteSourceId,
    this.compteDestinationId,
  });

  factory BankOperation.fromJson(Map<String, dynamic> json) {
    final rawDate = json['dateOperation'];
    DateTime date;
    if (rawDate is String) {
      date = DateTime.tryParse(rawDate) ??
          DateTime.tryParse(rawDate.replaceFirst(' ', 'T')) ??
          DateTime.now();
    } else if (rawDate is num) {
      date = DateTime.fromMillisecondsSinceEpoch(rawDate.toInt());
    } else {
      date = DateTime.now();
    }

    return BankOperation(
      id: json['id'] != null ? (json['id'] as num).toInt() : 0,
      type: json['type'] as String? ?? 'OPERATION',
      montant: json['montant'] != null ? (json['montant'] as num).toDouble() : 0.0,
      dateOperation: date,
      compteSourceId: json['compteSourceId'] as String? ?? '',
      compteDestinationId: json['compteDestinationId'] as String?,
    );
  }

  /// Types connus du backend
  static const String depot = 'DEPOT';
  static const String retrait = 'RETRAIT';
  static const String virement = 'VIREMENT';
  static const String autorisationCredit = 'AUTORISATION_CREDIT';

  bool get isDebit => type == retrait || type == virement;
  bool get isCredit => type == depot || type == autorisationCredit;

  @override
  List<Object?> get props => [id, type, montant, dateOperation];
}

// --- Requetes d'operation -------------------------------------

/// Corps de POST /depot et POST /retrait
class AmountRequest extends Equatable {
  final double montant;

  const AmountRequest({required this.montant});

  Map<String, dynamic> toJson() => {'montant': montant};

  @override
  List<Object?> get props => [montant];
}

/// Corps de POST /virement
class TransferRequest extends Equatable {
  final String destId;
  final double montant;

  const TransferRequest({required this.destId, required this.montant});

  Map<String, dynamic> toJson() => {
        'destId': destId,
        'montant': montant,
      };

  @override
  List<Object?> get props => [destId, montant];
}

/// Corps de POST /client/changer-pin
class ChangePinRequest extends Equatable {
  final String ancienPin;
  final String nouveauPin;

  const ChangePinRequest({
    required this.ancienPin,
    required this.nouveauPin,
  });

  Map<String, dynamic> toJson() => {
        'ancienPin': ancienPin,
        'nouveauPin': nouveauPin,
      };

  @override
  List<Object?> get props => []; // Aucune donnee sensible dans les props
}

// --- Etat Edge/Cloud ------------------------------------------

/// Statut possible d'une operation dans la file Edge
enum EdgeSyncStatus {
  /// En attente de synchronisation vers le Cloud
  pending,

  /// Synchronisee avec succes sur le Cloud
  synced,

  /// Echec de synchronisation (erreur metier definitive)
  failed,

  /// Traitee directement sur le Cloud (pas passee par l'Edge)
  processedCloud,

  /// Bloquee par l'IA anti-fraude
  fraudBlocked,

  /// Statut inconnu
  unknown,
}

/// Representation de l'etat Edge/Cloud affiche dans l'UI
class EdgeCloudStatus extends Equatable {
  final EdgeSyncStatus status;
  final String? message;
  final String? operationType;
  final double? montant;
  final DateTime? timestamp;

  const EdgeCloudStatus({
    required this.status,
    this.message,
    this.operationType,
    this.montant,
    this.timestamp,
  });

  /// Construit depuis la reponse texte du backend Spring Boot.
  factory EdgeCloudStatus.fromApiMessage(
    String message, {
    String? operationType,
    double? montant,
  }) {
    EdgeSyncStatus status;
    if (message.startsWith('[EDGE LOCAL]')) {
      status = EdgeSyncStatus.pending;
    } else if (message.startsWith('[CLOUD CENTRAL]')) {
      status = EdgeSyncStatus.processedCloud;
    } else if (message.startsWith('[BLOCAGE IA]')) {
      status = EdgeSyncStatus.fraudBlocked;
    } else {
      status = EdgeSyncStatus.processedCloud;
    }
    return EdgeCloudStatus(
      status: status,
      message: message,
      operationType: operationType,
      montant: montant,
      timestamp: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [status, operationType, montant, timestamp];
}

// --- Erreur API -----------------------------------------------

/// Representation d'un echec API (utilisee dans l'UI)
class ApiFailure extends Equatable {
  final int? statusCode;
  final String message;

  const ApiFailure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [statusCode, message];
}

/// Session titulaire avec duree de validite du token
class ClientSession extends Equatable {
  final String token;
  final String compteId;
  final String titulaire;
  final DateTime expiresAt;

  const ClientSession({
    required this.token,
    required this.compteId,
    required this.titulaire,
    required this.expiresAt,
  });

  bool get hasValidToken => DateTime.now().isBefore(expiresAt);

  @override
  List<Object?> get props => [token, compteId, titulaire, expiresAt];
}
