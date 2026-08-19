import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _learningLanguage = 'Englisch';

  bool _loading = false;
  String? _error;

  final _authService = AuthService();
  final _profileService = ProfileService();

  Future<void> _createAccount() async {
  setState(() {
    _loading = true;
    _error = null;
  });

  try {
    final response = await _authService.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (response.user == null || response.session == null) {
  throw Exception(
    'Registrierung erfolgreich, aber keine aktive Sitzung vorhanden.',
  );
}

    await _profileService.createProfile(
      name: _nameController.text.trim(),
      nativeLanguage: 'de',
      learningLanguage: 'en',
    );

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    }
  } catch (error) {
    setState(() {
      _error = error.toString();
    });
  } finally {
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }
}

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'WORLD FOR WORD',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Lerne die Welt um dich herum.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 48),

                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Wie heißt du?',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-Mail',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Passwort',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _learningLanguage,
                  decoration: const InputDecoration(
                    labelText: 'Ich möchte lernen',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Englisch',
                      child: Text('Englisch'),
                    ),
                    DropdownMenuItem(
                      value: 'Spanisch',
                      child: Text('Spanisch'),
                    ),
                    DropdownMenuItem(
                      value: 'Französisch',
                      child: Text('Französisch'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _learningLanguage = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 24),

                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: _loading ? null : _createAccount,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('Meine Welt beginnen'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}