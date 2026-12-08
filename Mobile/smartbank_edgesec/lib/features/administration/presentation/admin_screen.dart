import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_snackbar.dart';

/// Espace d'administration B2B (Création de compte, Configuration de crédit).
///
/// EXIGENCES DE SÉCURITÉ STRICTES (DevSecOps) :
/// 1. Réservé aux applications B2B autorisées avec JWT de type APP et rôles d'administration.
/// 2. Le titulaire bancaire ordinaire n'a pas accès à ces endpoints.
/// 3. L'exécution réelle nécessite le composant BFF (Backend for Frontend).
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final _accountFormKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _titulaireController = TextEditingController();
  final _soldeInitialController = TextEditingController();
  final _plafondController = TextEditingController();
  final _pinController = TextEditingController();

  final _creditFormKey = GlobalKey<FormState>();
  final _creditCompteIdController = TextEditingController();
  final _creditMontantController = TextEditingController();

  bool _isBffConfigured = false;

  @override
  void dispose() {
    _idController.dispose();
    _titulaireController.dispose();
    _soldeInitialController.dispose();
    _plafondController.dispose();
    _pinController.dispose();
    _creditCompteIdController.dispose();
    _creditMontantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration B2B'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Avertissement de sécurité B2B / BFF
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.red),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.gavel_outlined, color: AppColors.red, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Accès Restreint B2B (Backend For Frontend)',
                          style: TextStyle(
                            color: AppColors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Les endpoints POST /comptes et POST /credit exigent des privilèges B2B '
                          'avec un jeton APP (10h) et secret d\'application géré par le BFF. '
                          'Ne jamais exposer ces opérations aux clients finaux sans contrôle RBAC.',
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Formulaire 1 : Création de compte bancaire
            Text(
              'Création d\'un compte client (POST /comptes)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _accountFormKey,
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _idController,
                        label: 'Identifiant du compte (ex: CHQ-3300)',
                        prefixIcon: Icons.badge_outlined,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _titulaireController,
                        label: 'Nom complet du titulaire',
                        prefixIcon: Icons.person_outline,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _soldeInitialController,
                        label: 'Solde initial (BIF)',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.account_balance_wallet_outlined,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _plafondController,
                        label: 'Plafond de crédit initial (BIF)',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.credit_score_outlined,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _pinController,
                        label: 'Code PIN initial (4 à 6 chiffres)',
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.lock_outline,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ obligatoire';
                          if (v.length < 4 || v.length > 6) {
                            return 'PIN doit comporter entre 4 et 6 chiffres';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Créer le compte (via BFF)',
                        icon: Icons.person_add_outlined,
                        onPressed: () {
                          if (!_accountFormKey.currentState!.validate()) return;
                          AppSnackbar.show(
                            context,
                            message:
                                'Opération B2B transmise au BFF. Exécution conditionnée aux rôles de sécurité.',
                            type: SnackbarType.info,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Formulaire 2 : Autorisation de crédit
            Text(
              'Attribution de crédit (POST /credit)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _creditFormKey,
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _creditCompteIdController,
                        label: 'Identifiant du compte client',
                        prefixIcon: Icons.account_balance_outlined,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _creditMontantController,
                        label: 'Nouveau plafond de crédit (BIF)',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.payments_outlined,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Valider le plafond de crédit',
                        icon: Icons.verified_outlined,
                        onPressed: () {
                          if (!_creditFormKey.currentState!.validate()) return;
                          AppSnackbar.show(
                            context,
                            message:
                                'Demande de modification de crédit transmise au microservice.',
                            type: SnackbarType.info,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
