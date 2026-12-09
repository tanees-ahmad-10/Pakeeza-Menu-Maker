import 'package:drift/drift.dart';

class RestaurantProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  TextColumn get logoPath => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get whatsappNumber => text().nullable()();
  TextColumn get secondaryPhone => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get defaultHeading => text().withDefault(const Constant('Today’s Menu'))();
  TextColumn get closingMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
