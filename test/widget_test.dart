import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pakeeza_menu_maker/app/menu_maker_app.dart';
import 'package:pakeeza_menu_maker/core/database/app_database.dart';
import 'package:pakeeza_menu_maker/core/providers/database_provider.dart';

void main() {
  testWidgets('dashboard renders the product name and offline status', (tester) async {
    final database = AppDatabase.forTesting();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const PakeezaMenuMakerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menu Maker'), findsOneWidget);

    // The privacy note is near the bottom of the dashboard's scrollable list.
    await tester.scrollUntilVisible(
      find.text('Your data stays on this device'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Your data stays on this device'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });
}
