import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pakeeza_menu_maker/app/menu_maker_app.dart';
import 'package:pakeeza_menu_maker/core/database/app_database.dart';
import 'package:pakeeza_menu_maker/core/providers/database_provider.dart';

void main() {
  testWidgets('dashboard renders the product name and offline menu prompt', (tester) async {
    final database = AppDatabase.forTesting();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const PakeezaMenuMakerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menu Maker'), findsOneWidget);
    expect(find.text('Ready when you are.'), findsOneWidget);
    expect(find.text('Create today’s menu'), findsOneWidget);

    // Let Drift finish cancelling the dashboard's watched query before teardown.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await database.close();
    await tester.pump(const Duration(milliseconds: 1));
  });
}
