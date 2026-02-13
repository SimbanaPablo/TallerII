import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // Importa el splash
import 'screens/home_screen.dart';
import 'screens/hide_screen.dart';
import 'screens/reveal_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StegoApp());
}

class StegoApp extends StatelessWidget {
  const StegoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stegano App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // CAMBIO: Ahora iniciamos en SplashScreen
      home: const SplashScreen(), 
      routes: {
        '/home': (context) => const HomeScreen(),
        '/hide': (context) => const HideScreen(),
        '/reveal': (context) => const RevealScreen(),
      },
    );
  }
}