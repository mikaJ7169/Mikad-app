import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/couple_service.dart';
import 'screens/pairing_screen.dart';
import 'screens/home_screen.dart';
import 'screens/agenda_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/nudges_screen.dart';
import 'screens/settings_screen.dart';
import 'theme.dart';
import 'widgets/firebase_setup_notice.dart';
import 'widgets/tutorial_overlay.dart';

final FlutterLocalNotificationsPlugin localNotifications =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await _showLocalNotification(message.notification?.title, message.notification?.body);
}

Future<void> _showLocalNotification(String? title, String? body) async {
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosInit = DarwinInitializationSettings();
  await localNotifications.initialize(
    const InitializationSettings(android: androidInit, iOS: iosInit),
  );
  await localNotifications.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title ?? 'Mikadé 💚',
    body ?? '',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'mikade_channel',
        'Mikadé',
        channelDescription: 'Messages et rappels de votre couple',
        importance: Importance.high,
        priority: Priority.high,
        color: Color(0xFFFDE68A),
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );
}

bool firebaseReady = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await CoupleService.ensureFirebaseReady();
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    FirebaseMessaging.onMessage.listen((msg) {
      _showLocalNotification(msg.notification?.title, msg.notification?.body);
    });
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase non configuré : $e');
  }
  await CoupleService.restoreSession();
  runApp(const MikadeApp());
}

class MikadeApp extends StatelessWidget {
  const MikadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mikadé',
      debugShowCheckedModeBanner: false,
      theme: MikadeTheme.theme,
      home: FutureBuilder<SharedPreferences>(
        future: SharedPreferences.getInstance(),
        builder: (context, snap) {
          final prefs = snap.data;
          if (prefs == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (!firebaseReady) return const FirebaseSetupNotice();
          return CoupleService.isPaired
              ? const MainShell()
              : const PairingScreen();
        },
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const TutorialOverlay(
        storageKey: TutoKeys.home,
        steps: [
          TutorialStep(
            icon: Icons.home,
            title: 'Bienvenue dans Mikadé !',
            description:
                'Ceci est votre Accueil. Il affiche en grand le compte à rebours '
                'jusqu\'à votre prochain moment ensemble et le nombre de jours '
                'de votre relation.',
          ),
          TutorialStep(
            icon: Icons.favorite,
            title: 'Tout est partagé',
            description:
                'Chaque chose ajoutée par l\'un apparaît instantanément chez '
                'l\'autre. Explore les autres onglets, chaque onglet a son mini-tuto !',
          ),
        ],
        child: HomeScreen(),
      ),
      const TutorialOverlay(
        storageKey: TutoKeys.agenda,
        steps: [
          TutorialStep(
            icon: Icons.calendar_month,
            title: 'Agenda commun',
            description:
                'Ajoutez les moments où vous pouvez vous voir avec le bouton +. '
                'Le prochain apparaît automatiquement en compte à rebours sur l\'Accueil. '
                'Glisse sur un élément vers la gauche pour le supprimer.',
          ),
        ],
        child: AgendaScreen(),
      ),
      const TutorialOverlay(
        storageKey: TutoKeys.tasks,
        steps: [
          TutorialStep(
            icon: Icons.check_circle,
            title: 'To-do à deux',
            description:
                'Votre liste de choses à faire ensemble. Cochez quand c\'est fait — '
                'l\'autre le voit en direct et voit qui a coché ! Glisse à gauche pour supprimer.',
          ),
        ],
        child: TasksScreen(),
      ),
      const TutorialOverlay(
        storageKey: TutoKeys.gallery,
        steps: [
          TutorialStep(
            icon: Icons.photo_library,
            title: 'Galerie commune',
            description:
                'Vos photos et vidéos, visibles par vous deux. 📷 ajoute une photo, '
                '🎥 une vidéo. Touche une image pour l\'agrandir et la télécharger, '
                'appui long pour supprimer.',
          ),
        ],
        child: GalleryScreen(),
      ),
      const TutorialOverlay(
        storageKey: TutoKeys.nudges,
        steps: [
          TutorialStep(
            icon: Icons.chat_bubble,
            title: 'Penses à moi',
            description:
                'Envoie des petits mots et des idées-cadeaux en un tap. '
                'L\'autre reçoit une notification même si l\'app est fermée. '
                'Le bouton ✏️ permet d\'écrire un message personnalisé.',
          ),
        ],
        child: NudgesScreen(),
      ),
      const TutorialOverlay(
        storageKey: TutoKeys.settings,
        steps: [
          TutorialStep(
            icon: Icons.settings,
            title: 'Réglages',
            description:
                'Votre code de couple (pour connecter un nouvel appareil), '
                'la date anniversaire, et le bouton pour revoir ce tuto.',
          ),
        ],
        child: SettingsScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite, color: MikadeTheme.lightYellow, size: 20),
            const SizedBox(width: 8),
            const Text('Mikadé'),
          ],
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _tab = i),
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) {
          _pageController.animateToPage(
            i,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
          );
          setState(() => _tab = i);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), activeIcon: Icon(Icons.calendar_month), label: 'Agenda'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), activeIcon: Icon(Icons.check_circle), label: 'To-do'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library_outlined), activeIcon: Icon(Icons.photo_library), label: 'Galerie'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: 'Notifs'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Réglages'),
        ],
      ),
    );
  }
}
