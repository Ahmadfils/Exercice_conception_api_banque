import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// Écran éducatif et informatif sur la détection des fraudes par Intelligence Artificielle.
///
/// Thématique académique :
/// « Microservices et DevSecOps à l'ère de l'Intelligence Artificielle et de l'Edge Cloud Computing ».
///
/// Détaille :
/// 1. Le modèle Random Forest exporté au format ONNX (fraud_model.onnx)
/// 2. Le moteur d'inférence ONNX Runtime Java exécuté par IaAntiFraudeService
/// 3. Le seuil de décision probabiliste configuré à 0.5173954
/// 4. Les 13 descripteurs contextuels évalués lors de chaque transaction
class FraudAlertScreen extends StatelessWidget {
  const FraudAlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IA Anti-Fraude (ONNX)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Carte principale de présentation du modèle
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.blue, width: 1.5),
              ),
              child: Column(
                children: [
                  const Icon(Icons.psychology_outlined,
                      size: 48, color: AppColors.blue),
                  const SizedBox(height: 12),
                  const Text(
                    'Random Forest ONNX Runtime',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Modèle de Machine Learning entraîné et déployé au cœur du microservice Spring Boot pour l\'analyse en temps réel des transactions bancaires.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Paramètres clés du modèle
            Text(
              'Spécifications de l\'Inférence IA',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildParamRow(
                      'Fichier modèle',
                      'fraud_model.onnx',
                      Icons.file_present_outlined,
                    ),
                    const Divider(color: AppColors.grey),
                    _buildParamRow(
                      'Framework',
                      'ONNX Runtime Java 1.15+',
                      Icons.memory_outlined,
                    ),
                    const Divider(color: AppColors.grey),
                    _buildParamRow(
                      'Seuil de déclenchement',
                      '0.5173954',
                      Icons.tune_outlined,
                      highlight: true,
                    ),
                    const Divider(color: AppColors.grey),
                    _buildParamRow(
                      'Temps d\'inférence',
                      '< 5 ms (Edge & Cloud)',
                      Icons.speed_outlined,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Descripteurs contextuels analysés
            Text(
              'Variables contextuelles analysées (13 facteurs)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildFactorItem('1. Montant de la transaction (BIF)'),
                    _buildFactorItem('2. Type d\'opération (Dépôt / Retrait / Virement)'),
                    _buildFactorItem('3. Canal bancaire (ex. MOBILE / WEB)'),
                    _buildFactorItem('4. Détection de nouvel appareil'),
                    _buildFactorItem('5. Nouveau bénéficiaire de virement'),
                    _buildFactorItem('6. Échecs de connexion récents (24h)'),
                    _buildFactorItem('7. Score de réputation de l\'adresse IP'),
                    _buildFactorItem('8. Détection d\'IP étrangère ou anormale'),
                    _buildFactorItem('9. Province d\'émission (géolocalisation)'),
                    _buildFactorItem('10. Heure et jour de la semaine'),
                    _buildFactorItem('11. Nombre d\'opérations sur les dernières 24h'),
                    _buildFactorItem('12. Montant moyen habituel sur 30 jours'),
                    _buildFactorItem('13. Ratio d\'écart au profil historique'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Note de transparence DevSecOps
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.info_outline, color: AppColors.green, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Transparence DevSecOps :\n'
                      'L\'application mobile transmet uniquement les données autorisées. '
                      'L\'évaluation probabiliste est exécutée strictement côté serveur (Spring Boot) '
                      'pour garantir l\'intégrité des décisions et prévenir toute falsification du modèle.',
                      style: TextStyle(color: AppColors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParamRow(String label, String value, IconData icon,
      {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.grey),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: highlight ? AppColors.red : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 14, color: AppColors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
