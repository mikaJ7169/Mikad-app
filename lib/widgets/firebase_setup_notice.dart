import '../theme.dart';
import 'package:flutter/material.dart';

class FirebaseSetupNotice extends StatelessWidget {
  final String error;

  const FirebaseSetupNotice({super.key, this.error = ''});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: AppColors.bg),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 60),
            Icon(Icons.cloud_off, size: 80, color: AppColors.accent),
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
            Text(
              'Mikadé n\'a pas réussi à se connecter à Firebase.\n\n'
              'Vérifie la configuration (voir README du dépôt GitHub) '
              'et ta connexion internet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.lightText),
            ),
            if (error.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.navBar,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  'Message d\'erreur exact :\n$error',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: AppColors.accent,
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
