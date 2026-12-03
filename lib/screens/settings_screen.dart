import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/couple_service.dart';
import '../widgets/tutorial_overlay.dart';

Future<void> _resetAllTutos() async {
  for (final key in TutoKeys.all) {
    await TutorialOverlay.resetTutoStatic(key);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.favorite, color: Color(0xFFFDE68A), size: 40),
                const SizedBox(height: 8),
                const Text('Votre code Mikadé',
                    style: TextStyle(fontSize: 16, color: Color(0xFF9CC5B0))),
                const SizedBox(height: 6),
                Text(
                  CoupleService.coupleId ?? '—',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    color: Color(0xFFFDE68A),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text('Partager le code'),
                  onPressed: () {
                    Share.share(
                      'Rejoins-moi sur Mikadé ! Télécharge l\'app puis entre ce code : '
                      '${CoupleService.coupleId}',
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event_available, color: Color(0xFFFDE68A)),
            title: const Text('Définir notre date anniversaire'),
            subtitle: const Text('Pour le compteur de jours ensemble'),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1990),
                lastDate: DateTime.now(),
              );
              if (d == null) return;
              try {
                await CoupleService.setAnniversary(d);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur : ${e.toString()}'),
                      duration: const Duration(seconds: 8),
                    ),
                  );
                }
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.school, color: Color(0xFFFDE68A)),
            title: const Text('Revoir le tutoriel'),
            subtitle: const Text('Rejoue les explications de chaque onglet'),
            onTap: () async {
              await _resetAllTutos();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tuto réactivé ! Ferme et rouvre l\'app 💡'),
                  ),
                );
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(Icons.link_off, color: Colors.red.shade300),
            title: const Text('Se déconnecter de cet espace'),
            subtitle: const Text('Ta moitié garde toutes les données'),
            onTap: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Se déconnecter ?'),
                content: const Text(
                  'Tu pourras te reconnecter avec le même code à tout moment.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Annuler'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await CoupleService.unpair();
                    },
                    child: const Text('Déconnecter'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Center(
          child: Text(
            'Mikadé v1.0 — fait avec 💚',
            style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 13),
          ),
        ),
      ],
    );
  }
}
