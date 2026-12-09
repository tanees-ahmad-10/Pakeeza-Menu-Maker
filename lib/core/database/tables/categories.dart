import 'package:drift/drift.dart';

import 'restaurant_profiles.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId => integer().nullable().references(RestaurantProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get urduName => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
