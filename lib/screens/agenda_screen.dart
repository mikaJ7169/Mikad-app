import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);

  static const _months = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  static const _weekdays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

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
                      child: Text(
                        '${selected.day}/${selected.month}/${selected.year}',
                      ),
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
          final eventsByDay = <DateTime, List<QueryDocumentSnapshot>>{};
          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final ts = data['date'] as Timestamp?;
            if (ts == null) continue;
            final date = ts.toDate();
            final key = DateTime(date.year, date.month, date.day);
            (eventsByDay[key] ??= []).add(doc);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _monthHeader(),
              const SizedBox(height: 8),
              _weekdayHeader(),
              _monthGrid(eventsByDay),
              const SizedBox(height: 16),
              _upcomingList(docs),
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

  Widget _monthHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0xFFFDE68A)),
          onPressed: () => setState(
            () => _month = DateTime(_month.year, _month.month - 1, 1),
          ),
        ),
        Text(
          '${_months[_month.month - 1]} ${_month.year}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right, color: Color(0xFFFDE68A)),
          onPressed: () => setState(
            () => _month = DateTime(_month.year, _month.month + 1, 1),
          ),
        ),
      ],
    );
  }

  Widget _weekdayHeader() {
    return Row(
      children: _weekdays
          .map((d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: const TextStyle(
                        color: Color(0xFF9CC5B0), fontWeight: FontWeight.w600),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _monthGrid(Map<DateTime, List<QueryDocumentSnapshot>> eventsByDay) {
    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (firstDay.weekday - 1); // lundi = 0
    final today = DateTime.now();
    final cells = <Widget>[];
    for (var i = 0; i < leading; i++) {
      cells.add(const SizedBox());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_month.year, _month.month, day);
      final hasEvents = eventsByDay.containsKey(date);
      final isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      cells.add(
        GestureDetector(
          onTap: () => _showDayDetail(date, eventsByDay[date]),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isToday
                  ? const Color(0xFF2D6A4F)
                  : hasEvents
                      ? const Color(0xFF1C4A35)
                      : Colors.transparent,
              border: isToday
                  ? Border.all(color: const Color(0xFFFDE68A), width: 1.5)
                  : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day.toString(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        hasEvents ? FontWeight.w800 : FontWeight.w400,
                    color: hasEvents
                        ? const Color(0xFFFDE68A)
                        : Colors.white,
                  ),
                ),
                if (hasEvents)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE68A),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox());
    }
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      rows.add(
        Row(children: cells.sublist(i, i + 7).map((c) => Expanded(child: c)).toList()),
      );
    }
    return Column(children: rows);
  }

  void _showDayDetail(DateTime date, List<QueryDocumentSnapshot>? events) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C4A35),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(
              '${date.day} ${_months[date.month - 1]} ${date.year}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFDE68A),
              ),
            ),
            const SizedBox(height: 12),
            if (events == null || events.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Aucun moment prévu ce jour-là.',
                  style: TextStyle(color: Color(0xFF9CC5B0)),
                ),
              )
            else
              ...events.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final d = (data['date'] as Timestamp).toDate();
                return ListTile(
                  leading: const Icon(Icons.favorite,
                      color: Color(0xFFFDE68A)),
                  title: Text(data['title'] as String? ?? ''),
                  subtitle: Text(
                    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Color(0xFF9CC5B0)),
                    onPressed: () {
                      CoupleService.deleteEvent(doc.id);
                      Navigator.pop(ctx);
                    },
                  ),
                );
              }),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _upcomingList(List<QueryDocumentSnapshot> docs) {
    final now = DateTime.now();
    final upcoming = docs
        .map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final ts = data['date'] as Timestamp?;
          return MapEntry(doc, ts?.toDate());
        })
        .where((e) => e.value != null && e.value!.isAfter(now))
        .toList()
      ..sort((a, b) => a.value!.compareTo(b.value!));
    if (upcoming.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Aucun moment prévu.\nTouche le + pour en ajouter un 💚',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 15),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text('À VENIR',
              style: TextStyle(
                  color: Color(0xFFFDE68A), fontWeight: FontWeight.w700)),
        ),
        ...upcoming.map((e) {
          final data = e.key.data() as Map<String, dynamic>;
          final date = e.value!;
          final diff = date.difference(now);
          return Card(
            child: ListTile(
              leading: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    date.day.toString(),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFDE68A)),
                  ),
                  Text(
                    _months[date.month - 1].substring(0, 4),
                    style:
                        const TextStyle(fontSize: 11, color: Color(0xFF9CC5B0)),
                  ),
                ],
              ),
              title: Text(
                data['title'] as String? ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                diff.inDays > 0
                    ? 'Dans ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}'
                    : 'Aujourd\'hui ! 🎉',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Color(0xFF9CC5B0)),
                onPressed: () => CoupleService.deleteEvent(e.key.id),
              ),
            ),
          );
        }),
      ],
    );
  }
}
