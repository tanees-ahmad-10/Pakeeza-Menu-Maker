import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import 'data_transfer_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _name = TextEditingController(text: 'Pakeeza Naan Shop');
  final _phone = TextEditingController(text: '03339983617');
  final _secondaryPhone = TextEditingController(text: '03016336852');
  final _whatsapp = TextEditingController();
  final _address = TextEditingController();
  final _heading = TextEditingController(text: 'Today’s Menu');
  final _closing = TextEditingController();
  bool _loading = true;
  int? _profileId;
  String _launcherAlias = 'classic';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ref.read(appDatabaseProvider);
    final profiles = await db.select(db.restaurantProfiles).get();
    final identity = await (db.select(db.appSettings)..where((t) => t.key.equals('launcher_identity'))).getSingleOrNull();
    _launcherAlias = identity?.value ?? 'classic';
    if (!mounted) return;
    if (profiles.isNotEmpty) {
      final activeId = ref.read(activeRestaurantProfileProvider);
      final profile = profiles.firstWhere((item) => item.id == activeId, orElse: () => profiles.first);
      _profileId = profile.id;
      _name.text = profile.name;
      _phone.text = profile.phone ?? '';
      _secondaryPhone.text = profile.secondaryPhone ?? '';
      _whatsapp.text = profile.whatsappNumber ?? '';
      _address.text = profile.address ?? '';
      _heading.text = profile.defaultHeading;
      _closing.text = profile.closingMessage ?? '';
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _secondaryPhone.dispose();
    _whatsapp.dispose();
    _address.dispose();
    _heading.dispose();
    _closing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int?>(activeRestaurantProfileProvider, (previous, next) {
      if (next != null && previous != next) _load();
    });
    final db = ref.watch(appDatabaseProvider);
    return Scaffold(
    appBar: AppBar(title: const Text('Restaurant settings', style: TextStyle(fontWeight: FontWeight.w800))),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(18)),
                child: const Row(children: [
                  Icon(Icons.storefront, size: 32),
                  SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Your restaurant profile', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    SizedBox(height: 4),
                    Text('These details can appear in your daily WhatsApp menu.'),
                  ])),
                ]),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<RestaurantProfile>>(
                stream: db.select(db.restaurantProfiles).watch(),
                builder: (context, snapshot) {
                  final profiles = snapshot.data ?? const <RestaurantProfile>[];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const Text('Restaurant profiles', style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _profileId,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Active restaurant', prefixIcon: Icon(Icons.storefront)),
                              items: profiles.map((profile) => DropdownMenuItem<int>(
                                value: profile.id,
                                child: Text(profile.name, overflow: TextOverflow.ellipsis),
                              )).toList(),
                              onChanged: (id) { if (id != null) _switchProfile(id); },
                            ),
                          ),
                          IconButton(
                            tooltip: 'Make default',
                            onPressed: _profileId == null ? null : _makeDefault,
                            icon: Icon(profiles.any((p) => p.id == _profileId && p.isDefault) ? Icons.star : Icons.star_border),
                          ),
                        ]),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addProfile,
                            icon: const Icon(Icons.add),
                            label: const Text('Add restaurant'),
                          ),
                        ),
                        const Text('Each restaurant keeps its own dishes, categories and menu history.', style: TextStyle(fontSize: 12)),
                      ]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Restaurant / shop name *', prefixIcon: Icon(Icons.store))),
              const SizedBox(height: 12),
              TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Primary order number', prefixIcon: Icon(Icons.phone))),
              const SizedBox(height: 12),
              TextField(controller: _secondaryPhone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Secondary order number (optional)', prefixIcon: Icon(Icons.phone_android))),
              const SizedBox(height: 12),
              TextField(controller: _whatsapp, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'WhatsApp number', prefixIcon: Icon(Icons.chat))),
              const SizedBox(height: 12),
              TextField(controller: _address, decoration: const InputDecoration(labelText: 'Address (optional)', prefixIcon: Icon(Icons.location_on_outlined))),
              const SizedBox(height: 12),
              TextField(controller: _heading, decoration: const InputDecoration(labelText: 'Menu heading', prefixIcon: Icon(Icons.title))),
              const SizedBox(height: 12),
              TextField(controller: _closing, minLines: 2, maxLines: 3, decoration: const InputDecoration(labelText: 'Closing message (optional)', hintText: 'Thank you for your order')),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save restaurant details'),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.app_settings_alt),
                      title: Text('App name & icon', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('Choose the launcher name and icon shown on your Android home screen.'),
                    ),
                    DropdownButtonFormField<String>(
                      value: _launcherAlias,
                      decoration: const InputDecoration(labelText: 'Launcher appearance'),
                      items: const [
                        DropdownMenuItem(value: 'classic', child: Text('Pakeeza Menu Maker · Classic')),
                        DropdownMenuItem(value: 'minimal', child: Text('Pakeeza Menu · Minimal')),
                        DropdownMenuItem(value: 'naan', child: Text('Pakeeza Naan Shop · Naan icon')),
                      ],
                      onChanged: (value) { if (value != null) _setLauncherIdentity(value); },
                    ),
                    const SizedBox(height: 6),
                    const Text('Android may take a moment to refresh the launcher icon. These are built-in name and icon combinations.', style: TextStyle(fontSize: 12)),
                  ]),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.sync_alt),
                  title: const Text('Backup & restore', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Transfer your restaurant data to another device or restore a backup.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DataTransferPage(database: ref.read(appDatabaseProvider)),
                  )),
                ),
              ),
              const SizedBox(height: 8),
              const ListTile(leading: Icon(Icons.wifi_off), title: Text('Offline by design', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('Your restaurant profile, dishes and menus are stored locally on this device.')),
              const ListTile(leading: Icon(Icons.currency_exchange), title: Text('Currency: Pakistani Rupee (PKR)'), subtitle: Text('Prices are entered as whole rupee amounts.')),
            ],
          ),
    );
  }

  Future<void> _switchProfile(int id) async {
    final db = ref.read(appDatabaseProvider);
    final profile = await (db.select(db.restaurantProfiles)..where((t) => t.id.equals(id))).getSingle();
    ref.read(activeRestaurantProfileProvider.notifier).state = id;
    _profileId = id;
    _name.text = profile.name;
    _phone.text = profile.phone ?? '';
    _secondaryPhone.text = profile.secondaryPhone ?? '';
    _whatsapp.text = profile.whatsappNumber ?? '';
    _address.text = profile.address ?? '';
    _heading.text = profile.defaultHeading;
    _closing.text = profile.closingMessage ?? '';
    if (mounted) setState(() {});
  }

  Future<void> _addProfile() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add restaurant'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Restaurant name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Create')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    final db = ref.read(appDatabaseProvider);
    final id = await db.into(db.restaurantProfiles).insert(RestaurantProfilesCompanion.insert(name: name));
    await _switchProfile(id);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name profile created.')));
  }

  Future<void> _makeDefault() async {
    if (_profileId == null) return;
    final db = ref.read(appDatabaseProvider);
    await db.transaction(() async {
      await db.update(db.restaurantProfiles).write(const RestaurantProfilesCompanion(isDefault: Value(false)));
      await (db.update(db.restaurantProfiles)..where((t) => t.id.equals(_profileId!)))
          .write(const RestaurantProfilesCompanion(isDefault: Value(true)));
    });
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Default restaurant updated.')));
    }
  }

  Future<void> _setLauncherIdentity(String alias) async {
    try {
      await const MethodChannel('pakeeza/app_identity').invokeMethod<bool>(
        'setLauncher',
        {'alias': alias},
      );
      final db = ref.read(appDatabaseProvider);
      await db.into(db.appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: 'launcher_identity', value: alias),
      );
      if (mounted) setState(() => _launcherAlias = alias);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Launcher name and icon updated. Your home screen may refresh shortly.')),
      );
    } on PlatformException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not change launcher appearance: ${error.message ?? error.code}')),
      );
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not change launcher appearance: $error')),
      );
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your restaurant name.')));
      return;
    }
    final db = ref.read(appDatabaseProvider);
    final name = _name.text.trim();
    final heading = _heading.text.trim().isEmpty ? 'Today’s Menu' : _heading.text.trim();
    final companion = RestaurantProfilesCompanion(
      name: Value(name),
      phone: Value(_phone.text.trim().isEmpty ? null : _phone.text.trim()),
      secondaryPhone: Value(_secondaryPhone.text.trim().isEmpty ? null : _secondaryPhone.text.trim()),
      whatsappNumber: Value(_whatsapp.text.trim().isEmpty ? null : _whatsapp.text.trim()),
      address: Value(_address.text.trim().isEmpty ? null : _address.text.trim()),
      defaultHeading: Value(heading),
      closingMessage: Value(_closing.text.trim().isEmpty ? null : _closing.text.trim()),
      updatedAt: Value(DateTime.now()),
    );
    if (_profileId == null) {
      _profileId = await db.into(db.restaurantProfiles).insert(RestaurantProfilesCompanion.insert(
        name: name,
        phone: Value(_phone.text.trim().isEmpty ? null : _phone.text.trim()),
        secondaryPhone: Value(_secondaryPhone.text.trim().isEmpty ? null : _secondaryPhone.text.trim()),
        whatsappNumber: Value(_whatsapp.text.trim().isEmpty ? null : _whatsapp.text.trim()),
        address: Value(_address.text.trim().isEmpty ? null : _address.text.trim()),
        defaultHeading: Value(heading),
        closingMessage: Value(_closing.text.trim().isEmpty ? null : _closing.text.trim()),
      ));
    } else {
      await (db.update(db.restaurantProfiles)..where((table) => table.id.equals(_profileId!))).write(companion);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restaurant details saved on this device.')));
    }
  }
}
