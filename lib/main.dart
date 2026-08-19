import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/onboarding_screen.dart';
import 'features/home/home_screen.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vzaszkghzqoruyifmvit.supabase.co',
    publishableKey: 'sb_publishable_R-nuxfIthLGwxINNHW0rDw_DTsGIT97',
  );

  final supabaseService = SupabaseService();
  final message = await supabaseService.testConnection();
  debugPrint('SUPABASE TEST: $message');

  runApp(const WorldForWordApp());
}

class WorldForWordApp extends StatelessWidget {
  const WorldForWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'World for Word',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F8F3),
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF684F),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session == null) {
      return const OnboardingScreen();
    }

    return const HomeScreen();
  }
}
