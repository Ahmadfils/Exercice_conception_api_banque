import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class BankNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final bool isRead;

  const BankNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.icon,
    required this.color,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Liste des notifications d'activité bancaire & infrastructure
  final List<BankNotification> _notifications = [
    BankNotification(
      id: '1',
      title: 'Synchronisation Edge réussie',
      body:
          'Les opérations enregistrées sur le nœud Edge Burundi ont été répliquées sur Render Europe.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      icon: Icons.sync,
      color: AppColors.green,
    ),
    BankNotification(
      id: '2',
      title: 'Connexion sécurisée établie',
      body:
          'Nouvelle session client ouverte sous le canal MOBILE avec jeton JWT signé (expiration 15 min).',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      icon: Icons.security,
      color: AppColors.blue,
    ),
    BankNotification(
      id: '3',
      title: 'Surveillance IA active',
      body:
          'Modèle Random Forest ONNX opérationnel pour la vérification des flux financiers.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      icon: Icons.shield_outlined,
      color: AppColors.grey,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              tooltip: 'Tout effacer',
              onPressed: () => setState(() => _notifications.clear()),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.notifications_off_outlined,
                      size: 64, color: AppColors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune notification pour le moment',
                    style: TextStyle(color: AppColors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.grey),
              itemBuilder: (context, index) {
                final notif = _notifications[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: notif.color.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(notif.icon, color: notif.color, size: 22),
                  ),
                  title: Text(
                    notif.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      notif.body,
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 12),
                    ),
                  ),
                  trailing: Text(
                    '${notif.timestamp.hour.toString().padLeft(2, '0')}:${notif.timestamp.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                );
              },
            ),
    );
  }
}
