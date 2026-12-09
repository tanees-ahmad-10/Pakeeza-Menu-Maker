import 'package:drift/drift.dart' show Expression, OrderingTerm, Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';

class DishesPage extends ConsumerStatefulWidget {
  const DishesPage({super.key});

  @override
  ConsumerState<DishesPage> createState() => _DishesPageState();
}

class _DishesPageState extends ConsumerState<DishesPage> {
  String _search = '';
  int? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    ref.listen<int?>(activeRestaurantProfileProvider, (previous, next) {
      if (previous != next) setState(() => _categoryFilter = null);
    });
    final db = ref.watch(appDatabaseProvider);
    final profileId = ref.watch(activeRestaurantProfileProvider) ?? -1;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dish library', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(tooltip: 'Manage categories', onPressed: () => _manageCategories(context, db), icon: const Icon(Icons.folder_outlined)),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editDish(context, db),
        icon: const Icon(Icons.add),
        label: const Text('Add dish'),
      ),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              onChanged: (value) => setState(() => _search = value.trim().toLowerCase()),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search dishes...', isDense: true),
            ),
          ),
          StreamBuilder<List<Category>>(
            stream: (db.select(db.categories)..where((t) => t.profileId.equals(profileId))).watch(),
            builder: (context, snapshot) {
              final categories = snapshot.data ?? const <Category>[];
              return SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(label: const Text('All'), selected: _categoryFilter == null, onSelected: (_) => setState(() => _categoryFilter = null)),
                    ),
                    ...categories.map((category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(label: Text(category.name), selected: _categoryFilter == category.id, onSelected: (_) => setState(() => _categoryFilter = category.id)),
                    )),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<Dish>>(
              stream: (db.select(db.dishes)..where((t) => Expression.and([t.isActive.equals(true), t.profileId.equals(profileId)]))..orderBy([(t) => OrderingTerm.asc(t.name)])).watch(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return _EmptyState(icon: Icons.error_outline, title: 'Could not load dishes', detail: '${snapshot.error}');
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final all = snapshot.data!;
                final dishes = all.where((dish) {
                  final matchesSearch = dish.name.toLowerCase().contains(_search);
                  final matchesCategory = _categoryFilter == null || dish.categoryId == _categoryFilter;
                  return matchesSearch && matchesCategory;
                }).toList();
                if (dishes.isEmpty) {
                  return _EmptyState(
                    icon: Icons.restaurant_menu_outlined,
                    title: all.isEmpty ? 'Your dish library is empty' : 'No dishes found',
                    detail: all.isEmpty ? 'Add your regular items once. They will be ready whenever you prepare a daily menu.' : 'Try another search or category.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: dishes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final dish = dishes[index];
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: CircleAvatar(child: Icon(_dishIcon(dish.iconIndex))),
                        title: Text(dish.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(dish.defaultPrice > 0 ? 'Rs ${dish.defaultPrice}' : 'Price not set', style: const TextStyle(fontWeight: FontWeight.w700)),
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') await _editDish(context, db, dish: dish);
                              if (value == 'archive') {
                                await (db.update(db.dishes)..where((t) => t.id.equals(dish.id))).write(const DishesCompanion(isActive: Value(false)));
                              }
                              if (value == 'delete') await _confirmDelete(context, db, dish);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(value: 'archive', child: Text('Archive')),
                              PopupMenuItem(value: 'delete', child: Text('Delete permanently')),
                            ],
                          ),
                        ]),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _editDish(BuildContext context, AppDatabase db, {Dish? dish}) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: dish?.name ?? '');
    final price = TextEditingController(text: dish != null && dish.defaultPrice > 0 ? dish.defaultPrice.toString() : '');
    final categories = await (db.select(db.categories)..where((t) => t.profileId.equals(ref.read(activeRestaurantProfileProvider) ?? -1))).get();
    if (!context.mounted) return;
    int? categoryId = dish?.categoryId;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Text(dish == null ? 'Add a dish' : 'Edit dish', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 18),
                TextFormField(controller: name, autofocus: true, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Dish name (English or Urdu) *', prefixIcon: Icon(Icons.restaurant), helperText: 'Enter the name in either language.'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter a dish name' : null),
                const SizedBox(height: 12),
                TextFormField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Default price (optional)', prefixText: 'Rs ', hintText: 'Leave blank if not set'), validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final parsed = int.tryParse(value.trim());
                  return parsed == null || parsed < 0 ? 'Enter a valid whole-number price' : null;
                }),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  value: categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('Uncategorized')),
                    ...categories.map((category) => DropdownMenuItem<int?>(value: category.id, child: Text(category.name))),
                  ],
                  onChanged: (value) => setSheetState(() => categoryId = value),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final parsedPrice = int.tryParse(price.text.trim()) ?? 0;
                    if (dish == null) {
                      await db.into(db.dishes).insert(DishesCompanion.insert(
                        name: name.text.trim(),
                        defaultPrice: Value(parsedPrice),
                        profileId: Value(ref.read(activeRestaurantProfileProvider)),
                        categoryId: Value(categoryId),
                      ));
                    } else {
                      await (db.update(db.dishes)..where((t) => t.id.equals(dish.id))).write(DishesCompanion(
                        name: Value(name.text.trim()),
                        defaultPrice: Value(parsedPrice),
                        categoryId: Value(categoryId),
                        updatedAt: Value(DateTime.now()),
                      ));
                    }
                    if (sheetContext.mounted) Navigator.pop(sheetContext, true);
                  },
                  child: Text(dish == null ? 'Save dish' : 'Save changes'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
    name.dispose();
    price.dispose();
    if (saved == true && mounted) {
      ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text(dish == null ? 'Dish added' : 'Dish updated')));
    }
  }

  Future<void> _manageCategories(BuildContext context, AppDatabase db) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Dish categories'),
        content: SizedBox(
          width: 360,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            StreamBuilder<List<Category>>(
              stream: (db.select(db.categories)..where((t) => t.profileId.equals(ref.read(activeRestaurantProfileProvider) ?? -1))).watch(),
              builder: (context, snapshot) => ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  shrinkWrap: true,
                  children: (snapshot.data ?? []).map((category) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(category.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        await (db.update(db.dishes)..where((t) => t.categoryId.equals(category.id))).write(const DishesCompanion(categoryId: Value(null)));
                        await (db.delete(db.categories)..where((t) => t.id.equals(category.id))).go();
                      },
                    ),
                  )).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(controller: controller, decoration: const InputDecoration(labelText: 'New category name')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
          FilledButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await db.into(db.categories).insert(CategoriesCompanion.insert(name: controller.text.trim(), profileId: Value(ref.read(activeRestaurantProfileProvider))));
                controller.clear();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, AppDatabase db, Dish dish) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete dish?'),
        content: Text('“${dish.name}” will be permanently removed from your library. Historical menu snapshots will remain.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) await (db.delete(db.dishes)..where((t) => t.id.equals(dish.id))).go();
  }

  IconData _dishIcon(int index) => [Icons.rice_bowl, Icons.soup_kitchen, Icons.set_meal, Icons.local_dining, Icons.lunch_dining, Icons.egg_alt][index % 6];
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 14),
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(detail, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)),
      ]),
    ),
  );
}
