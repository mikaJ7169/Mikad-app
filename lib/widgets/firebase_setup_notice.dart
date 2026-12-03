import 'package:flutter/material.dart';

class FirebaseSetupNotice extends StatelessWidget {
  final String error;

  const FirebaseSetupNotice({super.key, this.error = ''});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFF0B2E20)),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 60),
            const Icon(Icons.cloud_off, size: 80, color: Color(0xFFFDE68A)),
            const SizedBox(height: 24),
            const Text(
              'Configuration Firebase requise',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Mikadé n\'a pas réussi à se connecter à Firebase.\n\n'
              'Vérifie la configuration (voir README du dépôt GitHub) '
              'et ta connexion internet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.5, color: Color(0xFFD1E8DB)),
            ),
            if (error.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF143D2B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  'Message d\'erreur exact :\n$error',
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: Color(0xFFFDE68A),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
