import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tuto guidé affiché au premier démarrage, onglet par onglet.
/// Les explications ne sont jamais stockées dans les onglets : elles
/// apparaissent en surimpression et disparaissent une fois validées.
class TutorialOverlay extends StatefulWidget {
  final String storageKey;
  final List<TutorialStep> steps;
  final Widget child;

  const TutorialOverlay({
    super.key,
    required this.storageKey,
    required this.steps,
    required this.child,
  });

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  int _index = 0;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _maybeShow();
  }

  Future<void> _maybeShow() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('tuto_${widget.storageKey}') ?? false;
    if (!seen && mounted) setState(() => _visible = true);
  }

  Future<void> _dismiss() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tuto_${widget.storageKey}', true);
    setState(() => _visible = false);
  }

  static Future<void> resetTutoStatic(String storageKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tuto_$storageKey', false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_visible) _buildOverlay(),
      ],
    );
  }

  Widget _buildOverlay() {
    final step = widget.steps[_index];
    final isLast = _index == widget.steps.length - 1;
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.75),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(step.icon, size: 48, color: const Color(0xFFFDE68A)),
                    const SizedBox(height: 16),
                    Text(
                      step.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: Color(0xFFD1E8DB),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _dismiss,
                          child: const Text('Passer'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (isLast) {
                              _dismiss();
                            } else {
                              setState(() => _index++);
                            }
                          },
                          child: Text(isLast ? 'C\'est parti !' : 'Suivant'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TutorialStep {
  final IconData icon;
  final String title;
  final String description;

  const TutorialStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class TutoKeys {
  static const home = 'home';
  static const agenda = 'agenda';
  static const tasks = 'tasks';
  static const gallery = 'gallery';
  static const nudges = 'nudges';
  static const settings = 'settings';

  static const all = [home, agenda, tasks, gallery, nudges, settings];
}
