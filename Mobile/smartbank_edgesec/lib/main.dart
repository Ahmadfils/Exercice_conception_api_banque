// ============================================================
// SmartBank EdgeSec — Point d'entrée principal
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app/app.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation des données de localisation pour le formatage des dates (fr)
  try {
    await initializeDateFormatting('fr', null);
    await initializeDateFormatting('fr_FR', null);
  } catch (e) {
    debugPrint('[INIT] Erreur initialisation date locale: $e');
  }

  // Orientation portrait uniquement (application bancaire)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configuration des notifications locales
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings =
      InitializationSettings(android: androidSettings);
  await flutterLocalNotificationsPlugin.initialize(settings: initSettings);

  runApp(
    const ProviderScope(
      child: SmartBankApp(),
    ),
  );
}
