import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    DateTime selected = DateTime.now().add(const Duration(days: 1));
    TimeOfDay time = const TimeOfDay(hour: 18, minute: 0);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nouveau moment ensemble'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Quoi ? (ex : ciné, week-end…)',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.calendar_month, color: Color(0xFFFDE68A)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: selected,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (d != null) setState(() => selected = d);
                      },
                      child: Text(_fmtDate(selected)),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.schedule, color: Color(0xFFFDE68A)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final t = await showTimePicker(context: ctx, initialTime: time);
                        if (t != null) setState(() => time = t);
                      },
                      child: Text(time.format(ctx)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final date = DateTime(
                  selected.year, selected.month, selected.day, time.hour, time.minute,
                );
                await CoupleService.addEvent(titleCtrl.text.trim(), date);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<QuerySnapshot>(
        stream: CoupleService.eventsStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Erreur : ${snap.error}'));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Aucun moment prévu.\nTouche le + pour en ajouter un 💚',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 16),
              ),
            );
          }
          final now = DateTime.now();
          final upcoming = docs
              .where((d) => (d.data() as Map<String, dynamic>)['date'] != null &&
                  ((d.data() as Map<String, dynamic>)['date'] as Timestamp)
                      .toDate()
                      .isAfter(now))
              .toList();
          final past = docs.where((d) => !upcoming.contains(d)).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 8),
                child: Text('À VENIR',
                    style: TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w700)),
              ),
              ...upcoming.map((d) => _tile(context, d)),
              if (past.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 16, bottom: 8),
                  child: Text('PASSÉS',
                      style:
                          TextStyle(color: Color(0xFF9CC5B0), fontWeight: FontWeight.w700)),
                ),
                ...past.map((d) => _tile(context, d, past: true)),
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

  Widget _tile(BuildContext context, QueryDocumentSnapshot doc, {bool past = false}) {
    final data = doc.data() as Map<String, dynamic>;
    final date = (data['date'] as Timestamp?)?.toDate() ?? DateTime.now();
    final diff = date.difference(DateTime.now());
    return Card(
      child: Opacity(
        opacity: past ? 0.55 : 1,
        child: ListTile(
          leading: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                date.day.toString(),
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFFFDE68A)),
              ),
              Text(
                _month(date),
                style: const TextStyle(fontSize: 12, color: Color(0xFF9CC5B0)),
              ),
            ],
          ),
          title: Text(
            data['title'] as String? ?? '',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            past
                ? 'Terminé'
                : diff.inDays > 0
                    ? 'Dans ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}'
                    : 'Aujourd\'hui ! 🎉',
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFF9CC5B0)),
            onPressed: () => CoupleService.deleteEvent(doc.id),
          ),
        ),
      ),
    );
  }

  String _month(DateTime d) {
    const months = ['janv', 'févr', 'mars', 'avr', 'mai', 'juin', 'juil', 'août', 'sept', 'oct', 'nov', 'déc'];
    return months[d.month - 1];
  }

  String _fmtDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}
