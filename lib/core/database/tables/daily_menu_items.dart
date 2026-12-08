import 'package:drift/drift.dart';

import 'daily_menus.dart';
import 'dishes.dart';

class DailyMenuItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get menuId => integer().references(DailyMenus, #id, onDelete: KeyAction.cascade)();
  IntColumn get dishId => integer().nullable().references(Dishes, #id, onDelete: KeyAction.setNull)();
  TextColumn get nameSnapshot => text()();
  IntColumn get priceSnapshot => integer()();
  TextColumn get categorySnapshot => text().nullable()();
  IntColumn get selectionOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  BoolColumn get isTemporary => boolean().withDefault(const Constant(false))();
  BoolColumn get isSpecial => boolean().withDefault(const Constant(false))();
}
