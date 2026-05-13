import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';

void main() {
  // Ensure Flutter is ready
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const ProviderScope(
      child: FinLogApp(),
    ),
  );
}

class FinLogApp extends StatelessWidget {
  const FinLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinLog',
      debugShowCheckedModeBanner: false,
      theme: FinLogTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
