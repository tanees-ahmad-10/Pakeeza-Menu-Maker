import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/announcements.dart';
import 'tables/app_settings.dart';
import 'tables/categories.dart';
import 'tables/daily_menu_items.dart';
import 'tables/daily_menus.dart';
import 'tables/dishes.dart';
import 'tables/restaurant_profiles.dart';
import 'tables/templates.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  RestaurantProfiles,
  Categories,
  Dishes,
  DailyMenus,
  DailyMenuItems,
  MenuTemplates,
  TemplateItems,
  Announcements,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'pakeeza_menu_maker.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
