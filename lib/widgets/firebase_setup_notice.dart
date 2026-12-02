import 'package:flutter/material.dart';

class FirebaseSetupNotice extends StatelessWidget {
  const FirebaseSetupNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFF0B2E20)),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(Icons.cloud_off, size: 80, color: Color(0xFFFDE68A)),
            SizedBox(height: 24),
            Text(
              'Configuration Firebase requise',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Mikadé a besoin d\'un projet Firebase pour synchroniser vos deux '
              'téléphones.\n\n'
              'Suis le guide « Configuration » du README du dépôt GitHub '
              '(section 5, environ 10 minutes, une seule fois).\n\n'
              'Ensuite, remplace android/app/google-services.json par ton vrai '
              'fichier et relance le build.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.5, color: Color(0xFFD1E8DB)),
            ),
          ],
        ),
      ),
    );
  }
}
