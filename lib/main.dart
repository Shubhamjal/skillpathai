import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/app_provider.dart';
import 'services/local_storage_service.dart';
import 'core/ai/ai_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local storage.
  final storage = LocalStorageService();
  await storage.initialize();

  // Initialize application data.
  final appProvider = AppProvider(storage);
  await appProvider.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppProvider>.value(
          value: appProvider,
        ),

        Provider<AIService>(
          create: (_) => AIService(),
          dispose: (_, service) => service.dispose(),
        ),
      ],
      child: const SkillPathApp(),
    ),
  );
}