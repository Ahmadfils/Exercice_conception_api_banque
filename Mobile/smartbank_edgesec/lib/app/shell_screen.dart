import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'theme/app_colors.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;

  const ShellScreen({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/operations')) return 1;
    if (location.startsWith('/history')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/operations');
        break;
      case 2:
        context.go('/history');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.grey.withOpacity(0.2),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (idx) => _onItemTapped(idx, context),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          indicatorColor: AppColors.blue.withOpacity(0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: AppColors.grey),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.blue),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_vert_circle_outlined, color: AppColors.grey),
              selectedIcon: Icon(Icons.swap_vert_circle, color: AppColors.blue),
              label: 'Opérations',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined, color: AppColors.grey),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.blue),
              label: 'Historique',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.grey),
              selectedIcon: Icon(Icons.person, color: AppColors.blue),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
