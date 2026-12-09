import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../daily_menu/presentation/daily_menu_page.dart';
import '../../dishes/presentation/dishes_page.dart';
import '../../history/presentation/history_page.dart';
import '../../settings/presentation/settings_page.dart';
import 'dashboard_page.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  bool _ready = false;

  late final _pages = <Widget>[
    DashboardPage(onNavigate: (index) => setState(() => _index = index)),
    const DailyMenuPage(),
    const DishesPage(),
    const HistoryPage(),
    const SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _initializeRestaurant();
  }

  Future<void> _initializeRestaurant() async {
    final db = ref.read(appDatabaseProvider);
    var profiles = await db.select(db.restaurantProfiles).get();
    if (profiles.isEmpty) {
      final id = await db.into(db.restaurantProfiles).insert(
        RestaurantProfilesCompanion.insert(
          name: 'Pakeeza Naan Shop',
          phone: const Value('03339983617'),
          secondaryPhone: const Value('03016336852'),
          isDefault: const Value(true),
        ),
      );
      profiles = await db.select(db.restaurantProfiles).get();
      ref.read(activeRestaurantProfileProvider.notifier).state = id;
    } else {
      final selected = profiles.firstWhere(
        (profile) => profile.isDefault,
        orElse: () => profiles.first,
      );
      ref.read(activeRestaurantProfileProvider.notifier).state = selected.id;
    }
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu_outlined), selectedIcon: Icon(Icons.restaurant_menu), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.fastfood_outlined), selectedIcon: Icon(Icons.fastfood), label: 'Dishes'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
