import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/providers/database_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(appDatabaseProvider);
    final profileId = ref.watch(activeRestaurantProfileProvider) ?? -1;
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning!' : now.hour < 17 ? 'Good afternoon!' : 'Good evening!';
    return SafeArea(
      child: StreamBuilder(
        stream: (db.select(db.dishes)..where((dish) => dish.profileId.equals(profileId))).watch(),
        builder: (context, snapshot) {
          final count = snapshot.data?.where((dish) => dish.isActive).length ?? 0;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Row(children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(color: AppTheme.forest, borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.restaurant_menu, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('PAKEEZA', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700, color: AppTheme.forest)),
                  Text('Menu Maker', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                ])),
                IconButton(onPressed: () => onNavigate(4), icon: const Icon(Icons.settings_outlined)),
              ]),
              const SizedBox(height: 28),
              Text(DateFormat('EEEE, d MMMM yyyy').format(now), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              Text(greeting, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Let’s prepare today’s menu.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF245447), Color(0xFF347461)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [
                    Expanded(child: Text('TODAY’S MENU', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w700))),
                    Icon(Icons.wifi_off, color: Colors.white70, size: 18),
                  ]),
                  const SizedBox(height: 22),
                  const Text('Ready when you are.', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('Choose dishes, set prices and prepare your WhatsApp message.', style: TextStyle(color: Colors.white70, height: 1.4)),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => onNavigate(1),
                    style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.forest, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
                    icon: const Icon(Icons.add),
                    label: const Text('Create today’s menu', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
              const SizedBox(height: 22),
              Row(children: [
                Expanded(child: _StatCard(label: 'Active dishes', value: '$count', icon: Icons.restaurant, onTap: () => onNavigate(2))),
                Expanded(child: _StatCard(label: 'Menu history', value: 'View', icon: Icons.history, onTap: () => onNavigate(3))),
              ]),
              const SizedBox(height: 26),
              Text('Quick access', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _QuickAction(icon: Icons.add_circle_outline, title: 'Add dish', subtitle: 'Grow your library', onTap: () => onNavigate(2))),
                const SizedBox(width: 12),
                Expanded(child: _QuickAction(icon: Icons.storefront_outlined, title: 'Restaurant', subtitle: 'Business details', onTap: () => onNavigate(4))),
              ]),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18)),
                child: const Row(children: [
                  Icon(Icons.lock_outline, color: AppTheme.forest),
                  SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Your data stays on this device', style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(height: 3),
                    Text('No account, cloud sync or internet needed.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ])),
                  Icon(Icons.check_circle, color: AppTheme.forest),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.onTap});
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Icon(icon, color: AppTheme.forest),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ])),
          ]),
        ),
      ),
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AppTheme.forest, size: 23),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ]),
      ),
    ),
  );
}
