import '../theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class NudgesScreen extends StatelessWidget {
  const NudgesScreen({super.key});

  static const defaultQuickMessages = [
    'Je pense à toi 💚',
    'J\'ai hâte de te voir !',
    'Tu me manques…',
    'Bonne journée ma moitié ☀️',
    'Bon wee-end ensemble 💛',
  ];

  Future<bool> _confirmDelete(BuildContext context, String label) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text('Veux-tu vraiment supprimer « $label » ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    return res ?? false;
  }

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

  Future<void> _showEditQuick(
      BuildContext context, List<String> messages, int? index) async {
    final ctrl = TextEditingController(
      text: index == null ? '' : messages[index],
    );
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(index == null ? 'Nouveau raccourci' : 'Modifier le raccourci'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Message raccourci'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          if (index != null)
            TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade300),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: ctx,
                  builder: (dctx) => AlertDialog(
                    title: const Text('Supprimer le raccourci ?'),
                    content: Text(
                        '« ${messages[index]} » sera retiré des raccourcis.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dctx, false),
                        child: const Text('Annuler'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade700),
                        onPressed: () => Navigator.pop(dctx, true),
                        child: const Text('Supprimer'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  final list = [...messages]..removeAt(index);
                  await CoupleService.setQuickMessages(list);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Supprimer'),
            ),
          ElevatedButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isEmpty) return;
              final list = [...messages];
              if (index == null) {
                list.add(text);
              } else {
                list[index] = text;
              }
              CoupleService.setQuickMessages(list);
              Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: CoupleService.coupleStream(),
            builder: (context, snap) {
              final data = snap.data?.data() as Map<String, dynamic>?;
              var messages = List<String>.from(
                  (data?['quickMessages'] as List?) ?? const []);
              if (messages.isEmpty) messages = [...defaultQuickMessages];
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...List.generate(messages.length, (i) {
                      return GestureDetector(
                        onLongPress: () =>
                            _showEditQuick(context, messages, i),
                        child: ActionChip(
                          backgroundColor: AppColors.navBar,
                          side: BorderSide(color: AppColors.block),
                          label: Text(
                            messages[i],
                            style: const TextStyle(color: Colors.white),
                          ),
                          onPressed: () => _send(context, messages[i]),
                        ),
                      );
                    }),
                    ActionChip(
                      backgroundColor: Colors.transparent,
                      side: BorderSide(color: AppColors.accent),
                      label: Icon(Icons.add,
                          size: 18, color: AppColors.accent),
                      onPressed: () => _showEditQuick(context, messages, null),
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Raccourcis : reste appuyé pour modifier ou supprimer',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
              ],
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
                  return Center(
                    child: Text(
                      'Envoyez-vous des petits mots 💬\nIls arrivent aussi en notification.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: AppColors.muted, fontSize: 16),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final from = data['from'] as String? ?? '';
                    final isMe = from == CoupleService.myName;
                    return Dismissible(
                      key: Key(doc.id),
                      direction: DismissDirection.horizontal,
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red.shade800,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade700,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          final confirmed = await _confirmDelete(context,
                              data['message'] as String? ?? 'ce mot');
                          if (confirmed) {
                            try {
                              await CoupleService.deleteNudge(doc.id);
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
                          }
                          return false;
                        }
                        await _editMessage(context, doc.id,
                            data['message'] as String? ?? '');
                        return false;
                      },
                      child: Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.accent
                                : AppColors.card,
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
                                  color: isMe
                                      ? AppColors.bg
                                      : Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                from,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isMe
                                      ? AppColors.bg
                                      : AppColors.muted,
                                ),
                              ),
                            ],
                          ),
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

  Future<void> _editMessage(
      BuildContext context, String id, String current) async {
    final ctrl = TextEditingController(text: current);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le mot'),
        content: TextField(controller: ctrl, autofocus: true, maxLines: 2),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                await CoupleService.updateNudge(id, ctrl.text.trim());
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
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
