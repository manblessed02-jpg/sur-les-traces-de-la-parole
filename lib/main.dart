import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SurLesTracesDeLaParoleApp());
}

class SurLesTracesDeLaParoleApp extends StatelessWidget {
  const SurLesTracesDeLaParoleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sur les traces de la Parole',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
