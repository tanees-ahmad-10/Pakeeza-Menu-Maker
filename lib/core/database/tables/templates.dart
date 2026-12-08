import 'package:drift/drift.dart';

import 'dishes.dart';

class MenuTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class TemplateItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId => integer().references(MenuTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get dishId => integer().nullable().references(Dishes, #id, onDelete: KeyAction.setNull)();
  TextColumn get nameSnapshot => text()();
  IntColumn get priceSnapshot => integer()();
  TextColumn get categorySnapshot => text().nullable()();
  IntColumn get selectionOrder => integer().withDefault(const Constant(0))();
}
