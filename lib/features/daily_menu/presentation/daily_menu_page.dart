import 'package:drift/drift.dart' show Expression, OrderingTerm, Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';

class DailyMenuPage extends ConsumerStatefulWidget {
  const DailyMenuPage({super.key});

  @override
  ConsumerState<DailyMenuPage> createState() => _DailyMenuPageState();
}

class _DailyMenuPageState extends ConsumerState<DailyMenuPage> {
  int? _menuId;
  bool _loading = true;
  final _announcement = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOrCreateMenu();
  }

  Future<void> _loadOrCreateMenu() async {
    final db = ref.read(appDatabaseProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final profileId = ref.read(activeRestaurantProfileProvider) ?? -1;
    final existing = await (db.select(db.dailyMenus)..where((table) => Expression.and([table.menuDate.equals(today), table.profileId.equals(profileId)]))..limit(1)).get();
    final menuId = existing.isNotEmpty
        ? existing.first.id
        : await db.into(db.dailyMenus).insert(DailyMenusCompanion.insert(menuDate: today, profileId: Value(profileId)));
    if (!mounted) return;
    setState(() {
      _menuId = menuId;
      _loading = false;
      _announcement.text = existing.isNotEmpty ? existing.first.announcementText ?? '' : '';
    });
  }

  @override
  void dispose() {
    _announcement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int?>(activeRestaurantProfileProvider, (previous, next) {
      if (next != null && previous != next && mounted) {
        setState(() => _loading = true);
        _loadOrCreateMenu();
      }
    });
    final db = ref.watch(appDatabaseProvider);
    final profileId = ref.watch(activeRestaurantProfileProvider) ?? -1;
    if (_loading || _menuId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final menuId = _menuId!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today’s menu', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(tooltip: 'Reset selection', onPressed: _resetMenu, icon: const Icon(Icons.restart_alt))],
      ),
      body: StreamBuilder<List<Dish>>(
        stream: (db.select(db.dishes)..where((table) => Expression.and([table.isActive.equals(true), table.profileId.equals(profileId)]))..orderBy([(table) => OrderingTerm.asc(table.name)])).watch(),
        builder: (context, dishSnapshot) {
          final dishes = dishSnapshot.data ?? const <Dish>[];
          return StreamBuilder<List<DailyMenuItem>>(
            stream: (db.select(db.dailyMenuItems)..where((table) => table.menuId.equals(menuId))..orderBy([(table) => OrderingTerm.asc(table.selectionOrder)])).watch(),
            builder: (context, itemSnapshot) {
              final selected = itemSnapshot.data ?? const <DailyMenuItem>[];
              final selectedIds = selected.map((item) => item.dishId).whereType<int>().toSet();
              final total = selected.where((item) => item.isAvailable).fold<int>(0, (sum, item) => sum + item.priceSnapshot);
              final hasUnpricedItems = selected.any((item) => item.isAvailable && item.priceSnapshot <= 0);
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Theme.of(context).colorScheme.primaryContainer),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()), style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(.75))),
                      const SizedBox(height: 8),
                      Text('${selected.length} items selected', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                      const SizedBox(height: 4),
                      Text(total <= 0 ? 'Menu value: Not set' : hasUnpricedItems ? 'Menu value: Rs $total + unpriced items' : 'Menu value: Rs $total', style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer)),
                    ]),
                  ),
                  const SizedBox(height: 22),
                  Row(children: [
                    Text('Choose dishes', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    TextButton(onPressed: () => _selectAll(dishes, selectedIds), child: const Text('Select all')),
                  ]),
                  if (dishSnapshot.connectionState == ConnectionState.waiting) const LinearProgressIndicator(),
                  if (dishes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('Your dish library is empty. Add dishes from the Dishes tab first.'),
                    ),
                  ...dishes.map((dish) {
                    final isSelected = selectedIds.contains(dish.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 7),
                      child: CheckboxListTile(
                        value: isSelected,
                        onChanged: (value) => value == true ? _addDish(dish, selected.length) : _removeDish(dish.id),
                        title: Text(dish.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        secondary: Text(dish.defaultPrice > 0 ? 'Rs ${dish.defaultPrice}' : 'No price', style: const TextStyle(fontWeight: FontWeight.w700)),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    );
                  }),
                  if (selected.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text('Selected menu prices', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Tap a price to change it for today only. Your dish library default price will stay unchanged.', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    ...selected.map((item) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        title: Text(item.nameSnapshot, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: item.priceSnapshot <= 0 ? const Text('No price set') : item.isTemporary ? const Text('Temporary price for today') : const Text('Default dish price'),
                        trailing: TextButton.icon(
                          onPressed: () => _editTodayPrice(item),
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: Text(item.priceSnapshot > 0 ? 'Rs ${item.priceSnapshot}' : 'Set price', style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    )),
                  ],
                  const SizedBox(height: 18),
                  Text('Announcement (optional)', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _announcement,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: 'e.g. Fresh naan available after 6 PM', alignLabelWithHint: true),
                    onChanged: (_) => _saveAnnouncement(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _announcementChip('Jumma Break'),
                    _announcementChip('Gas issue – Late opening'),
                    _announcementChip('No delivery'),
                    _announcementChip('Shop closed today'),
                  ]),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: () => _previewAndShare(db, menuId),
            icon: const Icon(Icons.share),
            label: const Text('Preview & share on WhatsApp'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
          ),
        ),
      ),
    );
  }

  Widget _announcementChip(String value) => ActionChip(
    label: Text(value),
    onPressed: () {
      setState(() => _announcement.text = value);
      _saveAnnouncement();
    },
  );

  Future<void> _addDish(Dish dish, int order) async {
    final db = ref.read(appDatabaseProvider);
    await db.into(db.dailyMenuItems).insert(DailyMenuItemsCompanion.insert(
      menuId: _menuId!,
      dishId: Value(dish.id),
      nameSnapshot: dish.name,
      priceSnapshot: dish.defaultPrice,
      selectionOrder: Value(order),
    ));
  }

  Future<void> _removeDish(int dishId) async {
    final db = ref.read(appDatabaseProvider);
    final matching = await (db.select(db.dailyMenuItems)..where((table) => table.menuId.equals(_menuId!))).get();
    final matches = matching.where((entry) => entry.dishId == dishId).toList();
    if (matches.isNotEmpty) await (db.delete(db.dailyMenuItems)..where((table) => table.id.equals(matches.first.id))).go();
  }

  Future<void> _selectAll(List<Dish> dishes, Set<int> selectedIds) async {
    var order = selectedIds.length;
    for (final dish in dishes) {
      if (!selectedIds.contains(dish.id)) await _addDish(dish, order++);
    }
  }

  Future<void> _editTodayPrice(DailyMenuItem item) async {
    final controller = TextEditingController(text: item.priceSnapshot > 0 ? item.priceSnapshot.toString() : '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change today’s price'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Today’s price (optional)', prefixText: 'Rs ', hintText: 'Leave blank if no price'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              final price = int.tryParse(value.trim());
              return price == null || price < 0 ? 'Enter a valid whole-number price' : null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true);
          }, child: const Text('Save for today')),
        ],
      ),
    );
    if (saved == true) {
      final price = int.tryParse(controller.text.trim()) ?? 0;
      await (ref.read(appDatabaseProvider).update(ref.read(appDatabaseProvider).dailyMenuItems)
        ..where((table) => table.id.equals(item.id))).write(DailyMenuItemsCompanion(
          priceSnapshot: Value(price),
          isTemporary: const Value(true),
        ));
    }
    controller.dispose();
  }

  Future<void> _resetMenu() async {
    final db = ref.read(appDatabaseProvider);
    await (db.delete(db.dailyMenuItems)..where((table) => table.menuId.equals(_menuId!))).go();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Today’s selection has been cleared. Your dish library is safe.')));
    }
  }

  Future<void> _saveAnnouncement() async {
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.dailyMenus)..where((table) => table.id.equals(_menuId!))).write(DailyMenusCompanion(
      announcementText: Value(_announcement.text.trim().isEmpty ? null : _announcement.text.trim()),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> _previewAndShare(AppDatabase db, int menuId) async {
    final items = await (db.select(db.dailyMenuItems)..where((table) => table.menuId.equals(menuId))..orderBy([(table) => OrderingTerm.asc(table.selectionOrder)])).get();
    if (items.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select at least one dish first.')));
      return;
    }
    final activeProfileId = ref.read(activeRestaurantProfileProvider);
    final profile = activeProfileId == null ? null : await (db.select(db.restaurantProfiles)..where((table) => table.id.equals(activeProfileId))).getSingleOrNull();
    final heading = profile?.defaultHeading ?? 'Today’s Menu';
    final buffer = StringBuffer();
    if (profile?.name.isNotEmpty == true) buffer.writeln('*${profile!.name}*');
    buffer.writeln('*$heading*');
    buffer.writeln(DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()));
    buffer.writeln();
    for (final item in items.where((item) => item.isAvailable)) {
      buffer.writeln(item.priceSnapshot > 0 ? '⭐ ${item.nameSnapshot} — Rs ${item.priceSnapshot} ⭐' : '⭐ ${item.nameSnapshot} ⭐');
    }
    if (_announcement.text.trim().isNotEmpty) {
      buffer.writeln();
      buffer.writeln(_announcement.text.trim());
    }
    final contact = profile?.whatsappNumber?.isNotEmpty == true ? profile!.whatsappNumber : profile?.phone;
    if (contact?.isNotEmpty == true) {
      buffer.writeln();
      buffer.writeln('Order: $contact');
    }
    final secondaryContact = profile?.secondaryPhone;
    if (secondaryContact?.isNotEmpty == true && secondaryContact != contact) {
      if (contact?.isNotEmpty != true) buffer.writeln();
      buffer.writeln('Order: $secondaryContact');
    }
    if (profile?.closingMessage?.isNotEmpty == true) {
      buffer.writeln();
      buffer.writeln(profile!.closingMessage);
    }
    final message = buffer.toString().trim();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Message preview', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 360),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(16)),
            child: SingleChildScrollView(child: SelectableText(message)),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              await Share.share(message);
              if (sheetContext.mounted) Navigator.pop(sheetContext);
            },
            icon: const Icon(Icons.share),
            label: const Text('Share message'),
          ),
        ]),
      ),
    );
    await (db.update(db.dailyMenus)..where((table) => table.id.equals(menuId))).write(DailyMenusCompanion(
      generatedMessage: Value(message),
      status: const Value('finalized'),
      finalizedAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
  }
}
