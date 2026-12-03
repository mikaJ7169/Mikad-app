import '../theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String? _selectedCategory;
  static const defaultCategories = ['Général', 'Séries', 'Lieux à visiter', 'Restos', 'Idées cadeaux'];

  static Map<String, Color> get categoryColors => <String, Color>{
    'Général': AppColors.muted,
    'Séries': AppColors.accent,
    'Lieux à visiter': Color(0xFF74C69D),
    'Restos': Color(0xFFB197FC),
    'Idées cadeaux': Color(0xFFF4A261),
  };

  Color _colorFor(String? cat) => categoryColors[cat] ?? const Color(0xFF74C69D);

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

  Future<void> _showAddDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    var category = 'Général';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nouvelle chose à faire'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Ex : réserver le resto 🍽️'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: [
                  ...defaultCategories.map((c) => DropdownMenuItem(
                        value: c,
                        child: Row(children: [
                          Icon(Icons.circle, color: _colorFor(c), size: 12),
                          const SizedBox(width: 8),
                          Text(c),
                        ]),
                      )),
                  const DropdownMenuItem(
                    value: '__other__',
                    child: Text('➕ Autre (nouvelle catégorie)…'),
                  ),
                ],
                onChanged: (v) async {
                  if (v == '__other__') {
                    final newCat = await _askCategory(ctx);
                    if (newCat != null && newCat.isNotEmpty) {
                      setState(() => category = newCat);
                    }
                  } else if (v != null) {
                    setState(() => category = v);
                  }
                },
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
                if (ctrl.text.trim().isEmpty) return;
                try {
                  await CoupleService.addTask(
                    ctrl.text.trim(),
                    category: category,
                  );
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

  Future<String?> _askCategory(BuildContext context) {
    final catCtrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: catCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Ex : Voyages, Jeux…'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, catCtrl.text.trim()),
            child: const Text('Créer'),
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
            return Center(
              child: Text(
                'Rien de prévu…\nAjoutez vos envies et projets ici ✨',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 16),
              ),
            );
          }
          bool isDone(QueryDocumentSnapshot d) {
            final data = d.data() as Map<String, dynamic>;
            return data['done'] as bool? ?? false;
          }

          final categories = <String>{};
          for (final d in docs) {
            final data = d.data() as Map<String, dynamic>;
            categories.add((data['category'] as String?) ?? 'Général');
          }
          final all = ['Toutes', ...categories]..sort((a, b) =>
              a == 'Toutes' ? -1 : b == 'Toutes' ? 1 : a.compareTo(b));
          final visible = _selectedCategory == null || _selectedCategory == 'Toutes'
              ? docs
              : docs
                  .where((d) =>
                      ((d.data() as Map<String, dynamic>)['category'] ??
                              'Général') ==
                      _selectedCategory)
                  .toList();
          final undone = visible.where((d) => !isDone(d)).toList();
          final done = visible.where(isDone).toList();

          return Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: all
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              c,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: (_selectedCategory ?? 'Toutes') == c,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = c),
                            selectedColor: AppColors.accent,
                            backgroundColor: AppColors.card,
                            labelStyle: TextStyle(
                              color: (_selectedCategory ?? 'Toutes') == c
                                  ? AppColors.bg
                                  : Colors.white,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (done.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 12),
                        child: Text(
                          '${undone.length} à faire · ${done.length} faites 💪',
                          style: TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ...undone.map((d) => _tile(d, false)),
                    if (done.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.only(left: 8, top: 16, bottom: 8),
                        child: Text('ACCOMPLIES',
                            style: TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w700)),
                      ),
                      ...done.map((d) => _tile(d, true)),
                    ],
                  ],
                ),
              ),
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
    final category = (data['category'] as String?) ?? 'Général';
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
        confirmDismiss: (_) async {
          final data = doc.data() as Map<String, dynamic>;
          return await _confirmDelete(
              context, data['text'] as String? ?? 'cette tâche');
        },
        onDismissed: (_) => CoupleService.deleteTask(doc.id),
        child: CheckboxListTile(
          value: done,
          onChanged: (v) => CoupleService.toggleTask(doc.id, v ?? false),
          title: Text(
            data['text'] as String? ?? '',
            style: TextStyle(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? AppColors.muted : Colors.white,
            ),
          ),
          subtitle: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _colorFor(category).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                      fontSize: 11, color: _colorFor(category)),
                ),
              ),
              const SizedBox(width: 8),
              if (done && data['doneBy'] != null)
                Expanded(
                  child: Text(
                    'Fait par ${data['doneBy']} ✅',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ),
    );
  }
}
