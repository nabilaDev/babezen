import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase safely
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized on $defaultTargetPlatform');
  } catch (e) {
    print('Firebase initialization failed: $e');
  }

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize timezone
  tz.initializeTimeZones();

  // Request permissions
  await _requestPermissions();

  runApp(const ProviderScope(child: BabyNutritionApp()));
}

Future<void> _requestPermissions() async {
  // Skip permissions on web
  if (kIsWeb) return;

  final permissions = <Permission>[];

  if (defaultTargetPlatform == TargetPlatform.android) {
    permissions.addAll([
      Permission.notification,
      Permission.camera,
      Permission.storage,
      Permission.photos,
    ]);
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    permissions.addAll([
      Permission.notification,
      Permission.camera,
      Permission.photos,
    ]);
  }

  await permissions.request();
}

class BabyNutritionApp extends ConsumerWidget {
  const BabyNutritionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'BabeZen',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
