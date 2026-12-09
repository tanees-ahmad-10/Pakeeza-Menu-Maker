import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

final activeRestaurantProfileProvider = StateProvider<int?>((ref) => null);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
