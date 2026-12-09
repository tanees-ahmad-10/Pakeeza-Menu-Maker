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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(restaurantProfiles, restaurantProfiles.isDefault);
            await m.addColumn(categories, categories.profileId);
            await m.addColumn(dishes, dishes.profileId);
            await m.addColumn(dailyMenus, dailyMenus.profileId);
            final profiles = await select(restaurantProfiles).get();
            int profileId;
            if (profiles.isEmpty) {
              profileId = await into(restaurantProfiles).insert(
                RestaurantProfilesCompanion.insert(
                  name: 'Pakeeza Naan Shop',
                  phone: const Value('03339983617'),
                  secondaryPhone: const Value('03016336852'),
                  isDefault: const Value(true),
                ),
              );
            } else {
              final defaultProfile = profiles.firstWhere(
                (profile) => profile.isDefault,
                orElse: () => profiles.first,
              );
              profileId = defaultProfile.id;
              await (update(restaurantProfiles)..where((t) => t.id.equals(profileId)))
                  .write(const RestaurantProfilesCompanion(isDefault: Value(true)));
            }
            await customStatement('UPDATE categories SET profile_id = ? WHERE profile_id IS NULL', [profileId]);
            await customStatement('UPDATE dishes SET profile_id = ? WHERE profile_id IS NULL', [profileId]);
            await customStatement('UPDATE daily_menus SET profile_id = ? WHERE profile_id IS NULL', [profileId]);
          }
        },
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
