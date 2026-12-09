import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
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
  final _customShortcutName = TextEditingController(text: 'Pakeeza Menu');
  Uint8List? _customIconBytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ref.read(appDatabaseProvider);
    final profiles = await db.select(db.restaurantProfiles).get();
    final savedName = await (db.select(db.appSettings)..where((t) => t.key.equals('custom_shortcut_name'))).getSingleOrNull();
    final savedIcon = await (db.select(db.appSettings)..where((t) => t.key.equals('custom_shortcut_icon'))).getSingleOrNull();
    if (savedName != null) _customShortcutName.text = savedName.value;
    if (savedIcon != null) {
      try { _customIconBytes = base64Decode(savedIcon.value); } catch (_) { _customIconBytes = null; }
    }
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
    _customShortcutName.dispose();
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
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.app_settings_alt),
                      title: Text('Custom app shortcut', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('Choose your own name and image from this device.'),
                    ),
                    TextField(
                      controller: _customShortcutName,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Home screen name',
                        hintText: 'e.g. Pakeeza Naan Shop',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _customIconBytes == null
                            ? const Icon(Icons.add_photo_alternate_outlined, size: 34)
                            : Image.memory(_customIconBytes!, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickCustomShortcutIcon,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(_customIconBytes == null ? 'Choose image' : 'Change image'),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _pinCustomShortcut,
                        icon: const Icon(Icons.add_to_home_screen),
                        label: const Text('Add custom icon to home screen'),
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Android creates a separate home-screen shortcut using your chosen image and name. Your original app icon remains available in the app drawer.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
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

  Future<void> _pickCustomShortcutIcon() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.single.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw const FormatException('The selected image could not be read.');
      }
      if (bytes.length > 5 * 1024 * 1024) {
        throw const FormatException('Please choose an image smaller than 5 MB.');
      }
      if (mounted) setState(() => _customIconBytes = bytes);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select image: $error')),
      );
    }
  }

  Future<void> _pinCustomShortcut() async {
    final label = _customShortcutName.text.trim();
    final bytes = _customIconBytes;
    if (label.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name for your home screen shortcut.')),
      );
      return;
    }
    if (bytes == null || bytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose an image for your shortcut first.')),
      );
      return;
    }
    try {
      final created = await const MethodChannel('pakeeza/app_identity').invokeMethod<bool>(
        'pinCustomShortcut',
        {'name': label, 'imageBytes': bytes},
      );
      if (created != true) {
        throw PlatformException(code: 'shortcut_not_created', message: 'Your launcher did not accept the shortcut request.');
      }
      final db = ref.read(appDatabaseProvider);
      await db.into(db.appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: 'custom_shortcut_name', value: label),
      );
      await db.into(db.appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: 'custom_shortcut_icon', value: base64Encode(bytes)),
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Android has received your custom shortcut request. Approve the pin prompt if it appears.')),
      );
    } on PlatformException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add shortcut: ${error.message ?? error.code}')),
      );
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add shortcut: $error')),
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
