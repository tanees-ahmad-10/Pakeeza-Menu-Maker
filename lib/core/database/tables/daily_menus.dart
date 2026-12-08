import 'package:drift/drift.dart';

class DailyMenus extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get menuDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get announcementText => text().nullable()();
  TextColumn get generatedMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get finalizedAt => dateTime().nullable()();
}
