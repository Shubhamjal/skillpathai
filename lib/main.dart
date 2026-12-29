import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/ai/ai_connection_manager.dart';
import 'core/ai/ai_service.dart';
import 'providers/app_provider.dart';
import 'providers/study_plan_provider.dart';
import 'providers/task_provider.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local storage.
  final storage = LocalStorageService();
  await storage.initialize();

  // Initialize application providers.
  final appProvider = AppProvider(storage);
  final taskProvider = TaskProvider(storage);
  final studyPlanProvider = StudyPlanProvider(storage);

  await Future.wait([
    appProvider.initialize(),
    taskProvider.initialize(),
    studyPlanProvider.initialize(),
  ]);

  // Initialize local AI service with persisted LM Studio configuration.
  final aiService = AIService.withStorage(storage);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
        ChangeNotifierProvider<TaskProvider>.value(value: taskProvider),
        ChangeNotifierProvider<StudyPlanProvider>.value(
          value: studyPlanProvider,
        ),
        ChangeNotifierProvider<AIConnectionManager>.value(
          value: aiService.connectionManager,
        ),
        Provider<AIService>.value(value: aiService),
      ],
      child: SkillPathApp(storage: storage),
    ),
  );
}
