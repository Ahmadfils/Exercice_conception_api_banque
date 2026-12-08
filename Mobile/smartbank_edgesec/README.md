# SmartBank EdgeSec — Application Mobile Bancaire Flutter

> **Thématique académique :**  
> *« Microservices et DevSecOps à l'ère de l'Intelligence Artificielle et de l'Edge Cloud Computing »*

---

## 1. Présentation Générale

**SmartBank EdgeSec** est une application mobile bancaire sous **Flutter & Android**, nativement interconnectée à un écosystème microservices **Spring Boot**. Elle intègre :
- Une **architecture Edge Cloud distribuée** (Nœud Edge local au Burundi et Cloud Central Render en Europe).
- Un moteur d'évaluation probabiliste des fraudes par **Intelligence Artificielle** fondé sur un modèle **Random Forest exporté au format ONNX** (`fraud_model.onnx`, seuil `0.5173954`).
- Une politique de sécurité **DevSecOps** rigoureuse (Double authentification JWT, chiffrement Keystore AES-GCM, révocation de session en 15 minutes, tolérance aux pannes et intégrité transactionnelle).
- Un respect absolu d'une charte graphique restreinte à **exactement six couleurs autorisées** : Blanc, Vert, Rouge, Noir, Bleu et Gris.

---

## 2. Architecture & Technologies

### 2.1 Frontend Mobile
- **Framework :** Flutter (Dart 3, Material Design 3).
- **Gestion d'état :** Riverpod (`AsyncNotifier`, `NotifierProvider`).
- **Navigation :** GoRouter avec redirection automatique basée sur le statut du JWT titulaire.
- **Client HTTP :** Dio avec intercepteurs de sécurité (`AuthInterceptor`), gestion fine des timeouts et mapping typé des erreurs.
- **Stockage sécurisé :** `flutter_secure_storage` utilisant Android Keystore (chiffrement matériel AES-GCM 256 bits).
- **Graphiques :** `fl_chart` alimenté strictement par les transactions réelles du compte.
- **Dates & Devises :** `intl` avec formatage en Francs Burundais (`BIF`) et dates Jackson.

### 2.2 Backend Spring Boot & Base de Données
- **Microservice Spring Boot** sécurisé par Spring Security et JJWT.
- **Rôles de sécurité :**
  - `ROLE_TITULAIRE` : Accès aux endpoints client (`/client/me`, `/depot`, `/retrait`, `/virement`, `/comptes/{id}/historique`, `/client/changer-pin`).
  - `ROLE_EDGE_SYNC` : Réservé au service de synchronisation d'infrastructure (`/sync/operation`).
  - `ROLE_APP` / B2B : Accès aux fonctions administratives (`/comptes`, `/credit`).
- **Inférence IA :** `IaAntiFraudeService` exécutant **ONNX Runtime Java** pour la détection temps réel des transactions frauduleuses.

---

## 3. Charte Graphique Stricte — Les 6 Couleurs Autorisées

Toutes les interfaces de l'application utilisent exclusivement la palette définie ci-dessous (classe `AppColors`) :

| Couleur | Code HEX | Rôle dans l'application |
|---|---|---|
| **Blanc** | `#FFFFFF` | Fonds clairs, cartes, textes sur surface sombre |
| **Vert** | `#008000` | Actions principales, succès, soldes positifs |
| **Rouge** | `#FF0000` | Erreurs, alertes, transactions bloquées par l'IA |
| **Noir** | `#000000` | Textes principaux, fond du mode sombre |
| **Bleu** | `#0000FF` | Navigation, liens, informations, nœud Edge |
| **Gris** | `#808080` | Textes secondaires, bordures, états neutres |

*Note : Les états pressés ou désactivés utilisent uniquement ces six teintes avec des canaux d'opacité définis.*

---

## 4. Double Authentification & Sécurité DevSecOps

L'architecture sépare formellement les deux niveaux d'accès :

```
┌────────────────────────────────────────────────────────┐
│ 1. Authentification Applicative B2B                    │
│    POST /api/banque/auth                               │
│    - Requiert clientId et clientSecret.                │
│    - Délivre un JWT APP valable 10 heures.             │
│    - Géré par le Backend For Frontend (BFF).           │
└──────────────────────────────────┬─────────────────────┘
                                   │
                                   ▼
┌────────────────────────────────────────────────────────┐
│ 2. Authentification du Titulaire Bancaire             │
│    POST /api/banque/client/login                       │
│    - Requiert compteId et pin (4 à 6 chiffres).        │
│    - Délivre un JWT CLIENT valable 15 minutes.         │
│    - Stocké dans le Keystore Android (AES-GCM).        │
│    - Effacement immédiat du PIN en mémoire vive.       │
│    - Verrouillage automatique après 5 échecs (423).    │
└────────────────────────────────────────────────────────┘
```

> **Avertissement DevSecOps :**  
> Conformément aux bonnes pratiques bancaires, le `clientSecret` B2B ne doit **jamais** être intégré dans le code de l'application cliente mobile. En production, un composant **BFF (Backend for Frontend)** détient le secret et sert de relais sécurisé. En environnement de développement, un flag d'injection temporaire est configurable via `bff_config.dart`.

---

## 5. Déploiement Hybride Edge Cloud (Burundi / Render Europe)

1. **Nœud Edge Burundi (Local) :**
   - Hôte Spring Boot local (port `8089`).
   - Base de données locale MySQL (XAMPP).
   - Inférence IA locale ONNX.
   - File d'attente persistante `edge_sync_queue`.
   - Message retourné : `[EDGE LOCAL] Opération enregistrée dans la file...`.

2. **Cloud Central Render (Europe) :**
   - Instance Spring Boot hébergée sur Render en HTTPS (`https://api-banque-expendadeur.onrender.com/api/banque`).
   - Base de données Clever Cloud MySQL.
   - Réception et application idempotente des opérations synchronisées.
   - Message retourné : `[CLOUD CENTRAL] Transaction exécutée avec succès...`.

3. **Boucle de synchronisation :**
   - Le service `EdgeCloudSyncService` scrute la file toutes les **10 secondes** (`fixedDelay = 10000ms`) pour propager les transactions locales vers le Cloud Central.

---

## 6. Modèle Random Forest ONNX & Détection des Fraudes

- **Fichier modèle :** `fraud_model.onnx` chargé au démarrage du microservice.
- **Seuil d'alerte :** `0.5173954` (au-delà, la transaction est rejetée avec HTTP `403` et préfixe `[BLOCAGE IA]`).
- **13 descripteurs contextuels évalués :**
  1. Montant de la transaction (BIF).
  2. Type d'opération (Dépôt / Retrait / Virement).
  3. Canal bancaire (ex: `MOBILE`).
  4. Nouvel appareil utilisateur.
  5. Nouveau compte bénéficiaire.
  6. Échecs d'authentification sur 24h.
  7. Indice de risque de l'adresse IP.
  8. Détection d'adresse IP étrangère.
  9. Province d'émission au Burundi.
  10. Heure et jour de la transaction.
  11. Fréquence transactionnelle sur 24h.
  12. Moyenne glissante sur 30 jours.
  13. Ratio de déviation statistique.

---

## 7. Commandes d'Exécution sur Windows

### 7.1 Prérequis
- Flutter SDK 3.24+ configuré dans le `PATH`.
- Android Studio avec Android SDK Platform 34.
- Java JDK 17 (Temurin ou Oracle).

### 7.2 Installation des dépendances
```powershell
cd G:\banque\Mobile\smartbank_edgesec
flutter pub get
```

### 7.3 Exécution des tests automatisés
```powershell
# Vérification du formatage Dart
dart format --output=none --set-exit-if-changed .

# Analyse statique et règles de lint
flutter analyze

# Exécution de la suite de tests (Unitaires, Modèles, Sécurité, Palette 6 couleurs)
flutter test
```

### 7.4 Lancement sur Émulateur Android
Pour communiquer avec un backend local tournant sur votre machine Windows hôte :
```powershell
flutter run -d emulator-5554 --dart-define=API_ENV=emulator
```

### 7.5 Génération de l'APK Android (Debug & Release)
```powershell
# Compilation de l'APK Debug
flutter build apk --debug

# Compilation de l'APK Release optimisé
flutter build apk --release
```
L'APK généré se trouvera dans :  
`build/app/outputs/flutter-apk/app-release.apk`

---

## 8. Structure du Projet

```text
smartbank_edgesec/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                   # Racine MaterialApp.router
│   │   ├── router.dart                # Configuration GoRouter & Redirections
│   │   ├── shell_screen.dart          # Barre de navigation (4 onglets)
│   │   └── theme/
│   │       ├── app_colors.dart        # Palette stricte 6 couleurs
│   │       ├── app_theme.dart         # Thèmes Material 3 clair & sombre
│   │       └── theme_provider.dart    # Gestionnaire de thème Riverpod
│   ├── core/
│   │   ├── config/                    # api_config.dart & bff_config.dart
│   │   ├── errors/                    # api_exception.dart typées
│   │   ├── network/                   # dio_provider.dart & auth_interceptor.dart
│   │   ├── security/                  # secure_token_storage.dart (Keystore)
│   │   └── utils/                     # format_utils.dart (BIF & Dates Jackson)
│   ├── features/
│   │   ├── auth/                      # Login, Splash, Session Riverpod
│   │   ├── dashboard/                 # Tableau de bord, cartes solde, fl_chart
│   │   ├── accounts/                  # Repository bancaire, profils
│   │   ├── deposits/                  # Dépôt, Retrait, Virement & Hub
│   │   ├── history/                   # Historique filtrable & Reçu détaillé
│   │   ├── pin_management/            # Changement de PIN & Révocation
│   │   ├── fraud_monitoring/          # Explications IA Random Forest ONNX
│   │   ├── edge_cloud/                # Diagnostic Burundi vs Render Europe
│   │   ├── notifications/             # Flux d'alertes sécurité & infrastructure
│   │   ├── settings/                  # Paramètres & Thème
│   │   └── administration/            # Endpoints B2B & Rôles
│   └── shared/
│       ├── models/                    # DTOs Dart conformes à Spring Boot
│       └── widgets/                   # Boutons, Champs, SnackBar
├── test/
│   ├── unit/                          # Tests unitaires modèles & sécurité
│   └── widget/                        # Test de conformité 6 couleurs
├── .github/workflows/ci.yml           # Pipeline DevSecOps automatisé
├── pubspec.yaml
├── analysis_options.yaml
├── .env.example
└── README.md
```

---

## 9. Licence & Mentions

Projet développé dans le cadre du projet académique **SmartBank EdgeSec** — *Microservices et DevSecOps à l'ère de l'Intelligence Artificielle et de l'Edge Cloud Computing*.
Tous droits réservés.
