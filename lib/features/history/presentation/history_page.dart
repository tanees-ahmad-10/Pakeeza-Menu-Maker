import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/database_provider.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(appDatabaseProvider);
    final profileId = ref.watch(activeRestaurantProfileProvider) ?? -1;
    return Scaffold(
      appBar: AppBar(title: const Text('Menu history', style: TextStyle(fontWeight: FontWeight.w800))),
      body: StreamBuilder(
        stream: (db.select(db.dailyMenus)..where((table) => table.profileId.equals(profileId))..orderBy([(table) => OrderingTerm.desc(table.menuDate)])).watch(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Could not load history: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final menus = snapshot.data!;
          if (menus.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.history, size: 52),
                  SizedBox(height: 14),
                  Text('No menus yet', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
                  SizedBox(height: 6),
                  Text('Your daily menus will appear here as you create them.', textAlign: TextAlign.center),
                ]),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: menus.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final menu = menus[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.restaurant_menu)),
                  title: Text(DateFormat('EEEE, d MMM yyyy').format(menu.menuDate), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(menu.announcementText?.isNotEmpty == true ? menu.announcementText! : (menu.generatedMessage == null ? 'Draft menu' : 'Message prepared')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final items = await (db.select(db.dailyMenuItems)
                      ..where((table) => table.menuId.equals(menu.id))
                      ..orderBy([(table) => OrderingTerm.asc(table.selectionOrder)])).get();
                    if (!context.mounted) return;
                    await showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      builder: (sheetContext) => ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(DateFormat('EEEE, d MMMM yyyy').format(menu.menuDate), style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 12),
                          ...items.map((item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.nameSnapshot),
                            trailing: Text('Rs ${item.priceSnapshot}'),
                          )),
                          if (menu.generatedMessage != null) const Divider(),
                          if (menu.generatedMessage != null) SelectableText(menu.generatedMessage!),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
