import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: CoupleService.coupleDoc.snapshots(),
      builder: (context, coupleSnap) {
        final anniversary = _readAnniversary(coupleSnap.data);
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _greeting(),
            const SizedBox(height: 20),
            _countdownCard(context),
            const SizedBox(height: 20),
            if (anniversary != null) _daysTogetherCard(anniversary),
          ],
        );
      },
    );
  }

  Widget _greeting() {
    final me = CoupleService.myName ?? 'Toi';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Coucou $me 👋',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        const Text(
          'Voici votre monde à deux',
          style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 15),
        ),
      ],
    );
  }

  Widget _countdownCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              '⏳ Prochain moment ensemble',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            StreamBuilder<QuerySnapshot>(
              stream: CoupleService.eventsStream(),
              builder: (context, snap) {
                final next = _nextEvent(snap.data?.docs);
                if (next == null) {
                  return Column(
                    children: [
                      const Text('Aucun moment prévu pour l\'instant'),
                      const SizedBox(height: 8),
                      Text(
                        'Ajoutez-en un dans l\'onglet Agenda 💚',
                        style: TextStyle(color: Colors.amber.shade200, fontSize: 13),
                      ),
                    ],
                  );
                }
                final data = next.data() as Map<String, dynamic>;
                final date = (data['date'] as Timestamp).toDate();
                final diff = date.difference(DateTime.now());
                final days = diff.inDays;
                final hours = diff.inHours % 24;
                final mins = diff.inMinutes % 60;
                return Column(
                  children: [
                    Text(
                      data['title'] as String? ?? 'Rendez-vous',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFDE68A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_fmtDate(date)} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(color: Color(0xFFD1E8DB)),
                    ),
                    const SizedBox(height: 16),
                    if (diff.isNegative)
                      const Text('🎉 C\'est maintenant ! Profitez 💛')
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _countBox(days, 'jours'),
                          const SizedBox(width: 10),
                          _countBox(hours, 'heures'),
                          const SizedBox(width: 10),
                          _countBox(mins, 'minutes'),
                        ],
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _countBox(int value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B2E20),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFDE68A),
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF9CC5B0))),
        ],
      ),
    );
  }

  Widget _daysTogetherCard(DateTime anniversary) {
    final days = DateTime.now().difference(anniversary).inDays;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.all_inclusive, color: Color(0xFFFDE68A), size: 36),
        title: Text('$days jour${days.abs() > 1 ? 's' : ''} ensemble 💚'),
        subtitle: const Text('Depuis votre début'),
      ),
    );
  }

  DateTime? _readAnniversary(DocumentSnapshot? doc) {
    if (doc == null || !doc.exists) return null;
    final data = doc.data() as Map<String, dynamic>?;
    final ts = data?['anniversary'] as Timestamp?;
    return ts?.toDate();
  }

  QueryDocumentSnapshot? _nextEvent(List<QueryDocumentSnapshot>? docs) {
    if (docs == null) return null;
    final now = DateTime.now();
    QueryDocumentSnapshot? next;
    DateTime? nextDate;
    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final date = (data['date'] as Timestamp).toDate();
      if (!date.isBefore(now) && (nextDate == null || date.isBefore(nextDate))) {
        next = doc;
        nextDate = date;
      }
    }
    return next;
  }

  String _fmtDate(DateTime d) {
    const days = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];
    return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
  }
}
