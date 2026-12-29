import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';

class SkillPathApp extends StatefulWidget {
  const SkillPathApp({super.key});

  @override
  State<SkillPathApp> createState() => _SkillPathAppState();
}

class _SkillPathAppState extends State<SkillPathApp> {
  ThemeMode themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      themeMode = themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SkillPath AI',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: SplashScreen(
        onThemeToggle: toggleTheme,
      ),
    );
  }
}