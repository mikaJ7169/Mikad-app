import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class NudgesScreen extends StatelessWidget {
  const NudgesScreen({super.key});

  static const quickMessages = [
    'Je pense à toi 💚',
    'J\'ai hâte de te voir !',
    'Bon wee-end ensemble 💛',
    'Tu me manques…',
    'Bonne journée ma moitié ☀️',
  ];

  Future<void> _send(BuildContext context, String message) async {
    try {
      await CoupleService.sendNudge(message);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: quickMessages
                  .map(
                    (m) => ActionChip(
                      backgroundColor: const Color(0xFF143D2B),
                      side: const BorderSide(color: Color(0xFF2D6A4F)),
                      label: Text(m, style: const TextStyle(color: Colors.white)),
                      onPressed: () => _send(context, m),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: CoupleService.nudgesStream(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Erreur : ${snap.error}'));
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Envoyez-vous des petits mots 💬\nIls arrivent aussi en notification.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 16),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final from = data['from'] as String? ?? '';
                    final isMe = from == CoupleService.myName;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFFFDE68A) : const Color(0xFF1C4A35),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: isMe
                                ? const Radius.circular(18)
                                : const Radius.circular(4),
                            bottomRight: isMe
                                ? const Radius.circular(4)
                                : const Radius.circular(18),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['message'] as String? ?? '',
                              style: TextStyle(
                                color: isMe ? const Color(0xFF0B2E20) : Colors.white,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              from,
                              style: TextStyle(
                                fontSize: 11,
                                color: isMe
                                    ? const Color(0xFF0B2E20)
                                    : const Color(0xFF9CC5B0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _customDialog(context),
        child: const Icon(Icons.edit),
      ),
    );
  }

  Future<void> _customDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ton petit mot'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Message'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await CoupleService.sendNudge(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );
  }
}
