import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../donnees/pet_match_api.dart';
import 'pet_match_theme.dart';
import '../pages/authentication_page.dart';
import '../pages/pet_match_home.dart';

class PetMatchApp extends StatelessWidget {
  const PetMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: PetMatchColors.forest,
      surface: PetMatchColors.paper,
      brightness: Brightness.light,
    ).copyWith(primary: PetMatchColors.forest, secondary: PetMatchColors.coral);

    return MaterialApp(
      title: 'Pet’Match',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: PetMatchColors.paper,
        textTheme: GoogleFonts.dmSansTextTheme(),
      ),
      home: const _PetMatchGate(),
    );
  }
}

class _PetMatchGate extends StatefulWidget {
  const _PetMatchGate();

  @override
  State<_PetMatchGate> createState() => _PetMatchGateState();
}

class _PetMatchGateState extends State<_PetMatchGate> {
  final _api = PetMatchApi();
  PetMatchSession? _session;
  bool _isRestoring = true;
  String? _restoreError;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    setState(() {
      _isRestoring = true;
      _restoreError = null;
    });
    try {
      _session = await _api.restoreSession();
    } on Object catch (error) {
      _restoreError = error.toString();
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  void _onAuthenticated(PetMatchSession session) {
    setState(() {
      _session = session;
      _restoreError = null;
    });
  }

  Future<void> _signOut() async {
    try {
      await _api.logout();
    } finally {
      if (mounted) {
        setState(() {
          _session = null;
          _restoreError = null;
        });
      }
    }
  }

  Future<void> _clearUnavailableSession() async {
    await _api.clearSession();
    if (mounted) {
      setState(() {
        _session = null;
        _restoreError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isRestoring) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_restoreError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Connexion au backend impossible.'),
                const SizedBox(height: 8),
                Text(_restoreError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _restoreSession,
                      child: const Text('Réessayer'),
                    ),
                    TextButton(
                      onPressed: _clearUnavailableSession,
                      child: const Text('Se déconnecter'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_session == null) {
      return AuthenticationPage(api: _api, onAuthenticated: _onAuthenticated);
    }
    return PetMatchHome(api: _api, user: _session!.user, onSignOut: _signOut);
  }
}
