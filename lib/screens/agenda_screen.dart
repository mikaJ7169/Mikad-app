import '../theme.dart';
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

  void _showError(Object e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : ${e.toString()}'),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  Future<void> _showAddDialog(BuildContext context,
      {QueryDocumentSnapshot? editDoc}) async {
    Map<String, dynamic>? editData;
    DateTime? editStart;
    DateTime? editEnd;
    if (editDoc != null) {
      editData = editDoc.data() as Map<String, dynamic>;
      editStart = (editData['date'] as Timestamp).toDate();
      editEnd = (editData['endDate'] as Timestamp?)?.toDate() ??
          editStart.add(const Duration(hours: 1));
    }
    final titleCtrl = TextEditingController(
        text: editData?['title'] as String? ?? '');
    final noteCtrl = TextEditingController(
        text: editData?['note'] as String? ?? '');
    DateTime selected =
        editStart ?? DateTime.now().add(const Duration(days: 1));
    DateTime endSelected = editEnd ?? selected;
    TimeOfDay start = TimeOfDay(
        hour: editStart?.hour ?? 18, minute: editStart?.minute ?? 0);
    TimeOfDay end = TimeOfDay(
        hour: editEnd?.hour ?? 20, minute: editEnd?.minute ?? 0);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(editDoc == null
              ? 'Nouveau moment ensemble'
              : 'Modifier le moment'),
          content: SingleChildScrollView(
            child: Column(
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
                    Icon(Icons.calendar_month, color: AppColors.accent),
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
                    Icon(Icons.play_arrow, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextButton(
                        onPressed: () async {
                          final t = await showTimePicker(
                              context: ctx, initialTime: start);
                          if (t != null) setState(() => start = t);
                        },
                        child: Text('Début ${start.format(ctx)}'),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.stop, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: endSelected,
                            firstDate: selected,
                            lastDate: DateTime(2100),
                          );
                          if (d != null) setState(() => endSelected = d);
                        },
                        child: Text(
                          'Fin le ${endSelected.day}/${endSelected.month}',
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () async {
                          final t = await showTimePicker(
                              context: ctx, initialTime: end);
                          if (t != null) setState(() => end = t);
                        },
                        child: Text('à ${end.format(ctx)}'),
                      ),
                    ),
                  ],
                ),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Note (facultatif : adresse, idée…)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final date = DateTime(selected.year, selected.month,
                    selected.day, start.hour, start.minute);
                final endDate = DateTime(endSelected.year, endSelected.month,
                    endSelected.day, end.hour, end.minute);
                if (!endDate.isAfter(date)) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'La fin doit être après le début — choisis une date/heure de fin plus tard.'),
                      ),
                    );
                  }
                  return;
                }
                try {
                  if (editDoc == null) {
                    await CoupleService.addEvent(
                      titleCtrl.text.trim(),
                      date,
                      endDate,
                      noteCtrl.text.trim(),
                    );
                  } else {
                    await CoupleService.updateEvent(
                      editDoc.id,
                      titleCtrl.text.trim(),
                      date,
                      endDate,
                      noteCtrl.text.trim(),
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text('Erreur : ${e.toString()}'),
                        duration: const Duration(seconds: 8),
                      ),
                    );
                  }
                }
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
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Erreur : ${snap.error}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.accent),
                ),
              ),
            );
          }
          final docs = snap.data?.docs ?? [];
          final eventsByDay = <DateTime, List<QueryDocumentSnapshot>>{};
          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final ts = data['date'] as Timestamp?;
            if (ts == null) continue;
            final start = ts.toDate();
            final end = (data['endDate'] as Timestamp?)?.toDate() ?? start;
            var day = DateTime(start.year, start.month, start.day);
            final lastDay = DateTime(end.year, end.month, end.day);
            while (!day.isAfter(lastDay)) {
              (eventsByDay[day] ??= []).add(doc);
              day = DateTime(day.year, day.month, day.day + 1);
            }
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
          icon: Icon(Icons.chevron_left, color: AppColors.accent),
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
          icon: Icon(Icons.chevron_right, color: AppColors.accent),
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
                    style: TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _monthGrid(Map<DateTime, List<QueryDocumentSnapshot>> eventsByDay) {
    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (firstDay.weekday - 1);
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
                  ? AppColors.block
                  : hasEvents
                      ? AppColors.card
                      : Colors.transparent,
              border: isToday
                  ? Border.all(color: AppColors.accent, width: 1.5)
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
                    fontWeight: hasEvents ? FontWeight.w800 : FontWeight.w400,
                    color:
                        hasEvents ? AppColors.accent : Colors.white,
                  ),
                ),
                if (hasEvents)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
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
        Row(
            children:
                cells.sublist(i, i + 7).map((c) => Expanded(child: c)).toList()),
      );
    }
    return Column(children: rows);
  }

  void _showDayDetail(DateTime date, List<QueryDocumentSnapshot>? events) {
    final hourHeight = 52.0;
    final blocks = <Positioned>[];
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    if (events != null) {
      for (final doc in events) {
        final data = doc.data() as Map<String, dynamic>;
        final evStart = (data['date'] as Timestamp).toDate();
        final evEnd = (data['endDate'] as Timestamp?)?.toDate() ??
            evStart.add(const Duration(hours: 1));
        final effStart = evStart.isBefore(dayStart) ? dayStart : evStart;
        final effEnd = evEnd.isAfter(dayEnd) ? dayEnd : evEnd;
        final startMinutes = effStart.difference(dayStart).inMinutes;
        final endMinutes = effEnd.difference(dayStart).inMinutes;
        final top = startMinutes / 60.0 * hourHeight;
        final height = (endMinutes - startMinutes) / 60.0 * hourHeight;
        blocks.add(
          Positioned(
            top: top,
            left: 52,
            right: 8,
            height: height < 24 ? 24 : height,
            child: GestureDetector(
              onTap: () => _showEventDetail(doc),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.block,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        data['title'] as String? ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                    Text(
                      '${evStart.day != evEnd.day || evEnd.difference(evStart).inHours >= 24 ? '${evStart.day}/${evStart.month} ' : ''}'
                      '${evStart.hour.toString().padLeft(2, '0')}:${evStart.minute.toString().padLeft(2, '0')}'
                      ' – ${evEnd.day != evStart.day ? '${evEnd.day}/${evEnd.month} ' : ''}'
                      '${evEnd.hour.toString().padLeft(2, '0')}:${evEnd.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                    if ((data['note'] as String? ?? '').isNotEmpty)
                      Text('📝 note',
                          style: TextStyle(fontSize: 10, color: AppColors.muted)),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollCtrl) => CustomScrollView(
          controller: scrollCtrl,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.muted,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_months[date.month - 1]} ${date.day} ${date.year}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                height: 24 * hourHeight,
                child: Stack(
                  children: [
                    ...List.generate(25, (h) {
                      return Positioned(
                        top: h * hourHeight,
                        left: 44,
                        right: 0,
                        child: Container(height: 1, color: AppColors.navBar),
                      );
                    }),
                    ...List.generate(24, (h) {
                      return Positioned(
                        top: h * hourHeight - 7,
                        left: 0,
                        width: 40,
                        child: Text(
                          '${h.toString().padLeft(2, '0')}h',
                          style: TextStyle(
                              fontSize: 10, color: AppColors.muted),
                        ),
                      );
                    }),
                    ...blocks,
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  void _showEventDetail(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final start = (data['date'] as Timestamp).toDate();
    final end = (data['endDate'] as Timestamp?)?.toDate() ??
        start.add(const Duration(hours: 1));
    final note = data['note'] as String? ?? '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(data['title'] as String? ?? ''),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🕐 ${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}'
              ' → ${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}',
            ),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('📝 Note', style: TextStyle(color: AppColors.accent)),
              Text(note),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showAddDialog(context, editDoc: doc);
            },
            child: const Text('Modifier'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700),
            onPressed: () async {
              final confirmed = await _confirmDelete(
                  ctx, data['title'] as String? ?? 'ce moment');
              if (confirmed) {
                Navigator.pop(ctx);
                try {
                  await CoupleService.deleteEvent(doc.id);
                } catch (e) {
                  _showError(e);
                }
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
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
      return Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Aucun moment prévu.\nTouche le + pour en ajouter un 💚',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 15),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text('À VENIR',
              style: TextStyle(
                  color: AppColors.accent, fontWeight: FontWeight.w700)),
        ),
        ...upcoming.map((e) {
          final data = e.key.data() as Map<String, dynamic>;
          final date = e.value!;
          final end = (data['endDate'] as Timestamp?)?.toDate();
          final diff = date.difference(now);
          return Card(
            child: ListTile(
              leading: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent),
                  ),
                  Text(
                    _months[date.month - 1].substring(0, 4),
                    style:
                        TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
              title: Text(
                data['title'] as String? ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}'
                    '${end != null ? ' – ${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}' : ''}'
                    ' · ${diff.inDays > 0 ? 'Dans ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}' : 'Aujourd\'hui ! 🎉'}',
                  ),
                  if ((data['note'] as String? ?? '').isNotEmpty)
                    Text(
                      '📝 ${data['note']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12, color: AppColors.muted),
                    ),
                ],
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete_outline,
                    color: AppColors.muted),
                onPressed: () async {
                  final confirmed = await _confirmDelete(context,
                      data['title'] as String? ?? 'ce moment');
                  if (confirmed) {
                    try {
                      await CoupleService.deleteEvent(e.key.id);
                    } catch (err) {
                      _showError(err);
                    }
                  }
                },
              ),
            ),
          );
        }),
      ],
    );
  }
}
