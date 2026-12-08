import 'package:flutter_test/flutter_test.dart';
import 'package:pakeeza_menu_maker/app/menu_maker_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('dashboard renders the product name and offline status', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PakeezaMenuMakerApp()));
    expect(find.text('Menu Maker'), findsOneWidget);
    expect(find.text('Works offline'), findsOneWidget);
  });
}
