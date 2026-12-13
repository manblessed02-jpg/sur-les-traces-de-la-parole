import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/sound_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Repli gracieux en mode hors-ligne si Firebase n'est pas joignable
  }
  await SoundService.instance.startBackgroundMusic();
  runApp(const SurLesTracesDeLaParoleApp());
}

class SurLesTracesDeLaParoleApp extends StatefulWidget {
  const SurLesTracesDeLaParoleApp({super.key});

  @override
  State<SurLesTracesDeLaParoleApp> createState() =>
      _SurLesTracesDeLaParoleAppState();
}

class _SurLesTracesDeLaParoleAppState extends State<SurLesTracesDeLaParoleApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      SoundService.instance.setAppBackgrounded(true);
    } else if (state == AppLifecycleState.resumed) {
      SoundService.instance.setAppBackgrounded(false);
    }
  }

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
