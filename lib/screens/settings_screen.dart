import '../theme.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../services/couple_service.dart';
import '../widgets/tutorial_overlay.dart';

Future<void> _resetAllTutos() async {
  for (final key in TutoKeys.all) {
    await TutorialOverlay.resetTutoStatic(key);
  }
}

Future<void> _switchIdentity(BuildContext context) async {
  try {
    final names =
        await CoupleService.fetchCoupleNames(CoupleService.coupleId ?? '');
    final owner = names?['ownerName'];
    final partner = names?['partnerName'];
    if (owner == null || partner == null) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Qui es-tu ?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              value: owner,
              groupValue: CoupleService.myName,
              activeColor: AppColors.accent,
              title: Text(owner),
              onChanged: (v) => Navigator.pop(ctx, v),
            ),
            RadioListTile<String>(
              value: partner,
              groupValue: CoupleService.myName,
              activeColor: AppColors.accent,
              title: Text(partner),
              onChanged: (v) => Navigator.pop(ctx, v),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    final other = choice == owner ? partner : owner;
    await CoupleService.switchIdentity(choice, other);
  } catch (e) {
    debugPrint('changement identité: $e');
  }
}

Future<void> _selectTheme(String name) async {
  MikadeApp.applyTheme(name);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('theme', name);
  try {
    await CoupleService.setTheme(name);
  } catch (_) {}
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
                Icon(Icons.favorite, color: AppColors.accent, size: 40),
                const SizedBox(height: 8),
                Text('Votre code Mikadé',
                    style: TextStyle(fontSize: 16, color: AppColors.muted)),
                const SizedBox(height: 6),
                Text(
                  CoupleService.coupleId ?? '—',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    color: AppColors.accent,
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
            leading: Icon(Icons.event_available, color: AppColors.accent),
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
            leading: Icon(Icons.badge, color: AppColors.accent),
            title: Text('Tu es : ${CoupleService.myName ?? '?'}'),
            subtitle: const Text('Ton prénom dans ce couple'),
            trailing: TextButton(
              onPressed: () => _switchIdentity(context),
              child: const Text('Changer'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.palette, color: AppColors.accent),
                    const SizedBox(width: 12),
                    const Text('Thème de l\'application',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              ...MikadePalette.all.map(
                (p) => RadioListTile<String>(
                  value: p.name,
                  groupValue: AppColors.currentName,
                  activeColor: AppColors.accent,
                  title: Row(
                    children: [
                      Icon(Icons.circle, color: p.accent, size: 14),
                      const SizedBox(width: 8),
                      Icon(Icons.circle, color: p.bg, size: 14),
                      const SizedBox(width: 10),
                      Text(p.name),
                    ],
                  ),
                  onChanged: (_) => _selectTheme(p.name),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(Icons.school, color: AppColors.accent),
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
        Center(
          child: Text(
            'Mikadé v1.0 — fait avec 💚',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
