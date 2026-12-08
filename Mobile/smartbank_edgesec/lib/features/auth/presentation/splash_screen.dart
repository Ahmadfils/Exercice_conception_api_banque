import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../domain/client_session_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Petit délai d'affichage pour la fluidité
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    final sessionState = ref.read(clientSessionProvider);

    sessionState.when(
      data: (session) {
        if (session != null && session.hasValidToken) {
          context.go('/dashboard');
        } else {
          context.go('/login');
        }
      },
      loading: () {
        // Attendre la résolution
        ref.listenManual(clientSessionProvider, (_, next) {
          next.whenData((s) {
            if (mounted) {
              if (s != null && s.hasValidToken) {
                context.go('/dashboard');
              } else {
                context.go('/login');
              }
            }
          });
        });
      },
      error: (_, __) => context.go('/login'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo SmartBank EdgeSec
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.blue.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.blue, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.account_balance,
                    size: 48,
                    color: AppColors.blue,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'SmartBank EdgeSec',
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Banque Mobile Sécurisée & Edge Computing',
                style: TextStyle(
                  color: AppColors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                color: AppColors.green,
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
