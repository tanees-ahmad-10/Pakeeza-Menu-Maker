import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_theme.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: AppTheme.forest, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.restaurant_menu, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('PAKEEZA', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700, color: AppTheme.forest)),
                  Text('Menu Maker', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                ]),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
            ],
          ),
          const SizedBox(height: 28),
          Text(today, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text('Good morning!', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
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
              Row(children: [
                const Expanded(child: Text('TODAY’S MENU', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w700))),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(30)), child: const Text('Not started', style: TextStyle(color: Colors.white, fontSize: 11))),
              ]),
              const SizedBox(height: 22),
              const Text('Ready when you are.', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Choose dishes, set prices and prepare your WhatsApp message.', style: TextStyle(color: Colors.white70, height: 1.4)),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () {},
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.forest, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
                icon: const Icon(Icons.add),
                label: const Text('Create today’s menu', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          const SizedBox(height: 26),
          Text('Quick access', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Row(children: const [
            Expanded(child: _QuickAction(icon: Icons.add_circle_outline, title: 'Add dish', subtitle: 'Grow your library')),
            SizedBox(width: 12),
            Expanded(child: _QuickAction(icon: Icons.history, title: 'Menu history', subtitle: 'Reuse a past menu')),
          ]),
          const SizedBox(height: 12),
          Row(children: const [
            Expanded(child: _QuickAction(icon: Icons.folder_copy_outlined, title: 'Templates', subtitle: 'Save regular menus')),
            SizedBox(width: 12),
            Expanded(child: _QuickAction(icon: Icons.storefront_outlined, title: 'Restaurant', subtitle: 'Business details')),
          ]),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18)),
            child: const Row(children: [
              Icon(Icons.wifi_off_rounded, color: AppTheme.forest),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Works offline', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 3),
                Text('Your menu data stays on this device.', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ])),
              Icon(Icons.check_circle, color: AppTheme.forest),
            ]),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppTheme.forest, size: 23),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
      ]),
    );
  }
}
