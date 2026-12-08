import 'package:flutter/material.dart';

import '../features/splash/splash_screen.dart';
import 'app_theme.dart';

class BudgetGoApp extends StatelessWidget {
  const BudgetGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BudgetGo',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
