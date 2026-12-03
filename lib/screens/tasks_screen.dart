import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle chose à faire'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Ex : réserver le resto 🍽️'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await CoupleService.addTask(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<QuerySnapshot>(
        stream: CoupleService.tasksStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Erreur : ${snap.error}'));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Rien de prévu…\nAjoutez vos envies et projets ici ✨',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 16),
              ),
            );
          }
          bool isDone(QueryDocumentSnapshot d) {
            final data = d.data() as Map<String, dynamic>;
            return data['done'] as bool? ?? false;
          }

          final undone = docs.where((d) => !isDone(d)).toList();
          final done = docs.where(isDone).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (done.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 12),
                  child: Text(
                    '${undone.length} à faire · ${done.length} faites ensemble 💪',
                    style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w600),
                  ),
                ),
              ...undone.map((d) => _tile(d, false)),
              if (done.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 16, bottom: 8),
                  child: Text('ACCOMPLIES',
                      style:
                          TextStyle(color: Color(0xFF9CC5B0), fontWeight: FontWeight.w700)),
                ),
                ...done.map((d) => _tile(d, true)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _tile(QueryDocumentSnapshot doc, bool done) {
    final data = doc.data() as Map<String, dynamic>;
    return Card(
      child: Dismissible(
        key: Key(doc.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red.shade800,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        onDismissed: (_) => CoupleService.deleteTask(doc.id),
        child: CheckboxListTile(
          value: done,
          onChanged: (v) => CoupleService.toggleTask(doc.id, v ?? false),
          title: Text(
            data['text'] as String? ?? '',
            style: TextStyle(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? const Color(0xFF9CC5B0) : Colors.white,
            ),
          ),
          subtitle: done && data['doneBy'] != null
              ? Text('Fait par ${data['doneBy']} ✅')
              : null,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ),
    );
  }
}
