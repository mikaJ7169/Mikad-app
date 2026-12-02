import 'package:firebase_core/firebase_core.dart';

/// Configuration Firebase pour la version web (iPhone / PWA).
///
/// À remplir UNE fois depuis la console Firebase :
/// Paramètres du projet → Vos apps → app Web → Config.
/// (Voir README, section « Configuration Firebase », étape 5b.)
const firebaseWebConfig = FirebaseOptions(
  apiKey: 'A_REMPLACER',
  appId: 'A_REMPLACER',
  messagingSenderId: 'A_REMPLACER',
  projectId: 'A_REMPLACER',
  authDomain: 'A_REMPLACER.firebaseapp.com',
  storageBucket: 'A_REMPLACER.appspot.com',
);
