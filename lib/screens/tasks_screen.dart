import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/couple_service.dart';
import '../theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String? _selectedCategory;
  List<String> _categories = [...CoupleService.defaultTaskCategories];
  bool _categoriesLoaded = false;

  static const _extraColors = <Color>[
    Color(0xFFF4A261),
    Color(0xFFB197FC),
    Color(0xFF74C69D),
    Color(0xFF64B5F6),
    Color(0xFFF06292),
    Color(0xFF4DB6AC),
    Color(0xFFFFB74D),
  ];

  static const _baseColors = <String, Color>{
    'Général': Color(0xFF9CC5B0),
    'Séries': Color(0xFFFDE68A),
    'Lieux à visiter': Color(0xFF74C69D),
    'Restos': Color(0xFFB197FC),
    'Idées cadeaux': Color(0xFFF4A261),
  };

  Color _colorFor(String? cat) {
    if (cat == null) return const Color(0xFF9CC5B0);
    final base = _baseColors[cat];
    if (base != null) return base;
    final index = _categories.indexOf(cat);
    return _extraColors[(index < 0 ? cat.length : index) % _extraColors.length];
  }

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

  Future<void> _saveCategories(List<String> cats) async {
    setState(() => _categories = cats);
    try {
      await CoupleService.setTaskCategories(cats);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${e.toString()}'),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    }
  }

  Future<String?> _askCategoryName(BuildContext context,
      {String initial = ''}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Ex : Voyages, Jeux…'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isEmpty) return Navigator.pop(ctx);
              Navigator.pop(ctx, name);
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  Future<void> _manageCategories(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Gérer les catégories'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final cat in _categories)
                        ListTile(
                          dense: true,
                          leading:
                              Icon(Icons.circle, color: _colorFor(cat), size: 14),
                          title: Text(cat),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () async {
                              final confirmed =
                                  await _confirmDelete(ctx, cat);
                              if (confirmed) {
                                final list = [..._categories]..remove(cat);
                                await _saveCategories(list);
                                setDialogState(() {});
                                if (ctx.mounted) Navigator.pop(ctx);
                              }
                            },
                          ),
                        ),
                      if (_categories.isEmpty)
                        Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Aucune catégorie. Crée-en une !',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Nouvelle catégorie'),
                  onPressed: () async {
                    final name = await _askCategoryName(ctx);
                    if (name != null && !_categories.contains(name)) {
                      await _saveCategories([..._categories, name]);
                      setDialogState(() {});
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    var category =
        _selectedCategory != null && _selectedCategory != 'Toutes'
            ? _selectedCategory!
            : (_categories.isNotEmpty ? _categories.first : 'Général');
    if (!_categories.contains(category)) {
      _categories = [..._categories, category];
      await _saveCategories(_categories);
    }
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
                decoration: const InputDecoration(
                    labelText: 'Ex : réserver le resto 🍽️'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _categories.contains(category) ? category : null,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: [
                  ..._categories.map((c) => DropdownMenuItem(
                        value: c,
                        child: Row(children: [
                          Icon(Icons.circle, color: _colorFor(c), size: 12),
                          const SizedBox(width: 8),
                          Text(c),
                        ]),
                      )),
                  const DropdownMenuItem(
                    value: '__other__',
                    child: Text('➕ Nouvelle catégorie…'),
                  ),
                ],
                onChanged: (v) async {
                  if (v == '__other__') {
                    final newCat = await _askCategoryName(ctx);
                    if (newCat != null && newCat.isNotEmpty) {
                      if (!_categories.contains(newCat)) {
                        await _saveCategories([..._categories, newCat]);
                      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<DocumentSnapshot>(
        stream: CoupleService.coupleStream(),
        builder: (context, catSnap) {
          if (!_categoriesLoaded) {
            final data = catSnap.data?.data() as Map<String, dynamic>?;
            final stored = List<String>.from(
                (data?['taskCategories'] as List?) ?? const []);
            if (stored.isNotEmpty) {
              _categories = stored;
              _categoriesLoaded = true;
            } else if (data != null && stored.isEmpty &&
                (data?['taskCategories'] == null)) {
              _categories = [...CoupleService.defaultTaskCategories];
              _categoriesLoaded = true;
            }
          }
          return StreamBuilder<QuerySnapshot>(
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

              final taskCategories = <String>{};
              for (final d in docs) {
                final data = d.data() as Map<String, dynamic>;
                taskCategories.add((data['category'] as String?) ?? 'Général');
              }
              for (final c in taskCategories) {
                if (!_categories.contains(c)) {
                  _categories = [..._categories, c];
                }
              }
              final all = ['Toutes', ..._categories]..sort((a, b) =>
                  a == 'Toutes'
                      ? -1
                      : b == 'Toutes'
                          ? 1
                          : a.compareTo(b));
              final visible =
                  _selectedCategory == null || _selectedCategory == 'Toutes'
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
                    child: Row(
                      children: [
                        Expanded(
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            children: all
                                .map(
                                  (c) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(
                                        c,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      selected:
                                          (_selectedCategory ?? 'Toutes') == c,
                                      onSelected: (_) =>
                                          setState(() => _selectedCategory = c),
                                      selectedColor: AppColors.accent,
                                      backgroundColor: AppColors.card,
                                      labelStyle: TextStyle(
                                        color:
                                            (_selectedCategory ?? 'Toutes') == c
                                                ? AppColors.onAccent
                                                : Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.settings,
                              color: AppColors.accent, size: 20),
                          onPressed: () => _manageCategories(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (done.isNotEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 8, bottom: 12),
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
                            padding: EdgeInsets.only(
                                left: 8, top: 16, bottom: 8),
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
          final confirmed = await _confirmDelete(
              context, data['text'] as String? ?? 'cette tâche');
          if (confirmed) {
            try {
              await CoupleService.deleteTask(doc.id);
            } catch (e) {
              if (mounted) {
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
        },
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
                  style:
                      TextStyle(fontSize: 11, color: _colorFor(category)),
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
