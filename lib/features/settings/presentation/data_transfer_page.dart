import 'dart:convert';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';

class DataTransferPage extends ConsumerStatefulWidget {
  const DataTransferPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<DataTransferPage> createState() => _DataTransferPageState();
}

class _DataTransferPageState extends ConsumerState<DataTransferPage> {
  bool _working = false;

  static const _tables = <String>[
    'restaurant_profiles',
    'categories',
    'dishes',
    'daily_menus',
    'daily_menu_items',
    'menu_templates',
    'template_items',
    'announcements',
    'app_settings',
  ];

  Future<void> _exportBackup() async {
    setState(() => _working = true);
    try {
      final data = <String, dynamic>{};
      for (final table in _tables) {
        final rows = await widget.database.customSelect('SELECT * FROM "$table"').get();
        data[table] = rows.map((row) => row.data).toList();
      }
      final backup = <String, dynamic>{
        'format': 'pakeeza-menu-maker-backup',
        'version': 1,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'appVersion': '2.0.0',
        'tables': data,
      };
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/pakeeza-menu-maker-backup-${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(backup), flush: true);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json', name: 'pakeeza-menu-maker-backup.json')],
        subject: 'Pakeeza Menu Maker backup',
        text: 'Transfer this backup file to another device, then import it in Pakeeza Menu Maker.',
      );
      if (mounted) _message('Backup file prepared. Save or send it to your other device.');
    } catch (error) {
      if (mounted) _message('Could not export backup: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _importBackup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace data on this device?'),
        content: const Text('Import replaces the existing restaurant data on this device with the contents of the selected backup. Export a backup of this device first if you want to keep its current data.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Continue')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _working = true);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final bytes = picked.files.single.bytes;
      if (bytes == null) throw const FormatException('The selected file could not be read.');
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['format'] != 'pakeeza-menu-maker-backup' ||
          decoded['version'] != 1 ||
          decoded['tables'] is! Map<String, dynamic>) {
        throw const FormatException('This is not a supported Pakeeza Menu Maker backup.');
      }
      final tables = decoded['tables'] as Map<String, dynamic>;
      for (final table in _tables) {
        if (tables[table] is! List) {
          throw FormatException('Backup is missing the $table data.');
        }
      }

      await widget.database.transaction(() async {
        for (final table in _tables.reversed) {
          await widget.database.customStatement('DELETE FROM "$table"');
        }
        for (final table in _tables) {
          final rows = tables[table] as List;
          for (final raw in rows) {
            if (raw is! Map<String, dynamic>) {
              throw FormatException('Invalid row in $table.');
            }
            final columns = raw.keys.toList();
            if (columns.isEmpty) continue;
            final columnSql = columns.map((column) => '"${column.replaceAll('"', '""')}"').join(', ');
            final placeholders = List.filled(columns.length, '?').join(', ');
            final values = columns.map((column) => raw[column]).toList();
            await widget.database.customStatement(
              'INSERT INTO "$table" ($columnSql) VALUES ($placeholders)',
              values,
            );
          }
        }
      });
      final profiles = await widget.database.select(widget.database.restaurantProfiles).get();
      if (profiles.isNotEmpty) {
        final active = profiles.firstWhere(
          (profile) => profile.isDefault,
          orElse: () => profiles.first,
        );
        ref.read(activeRestaurantProfileProvider.notifier).state = active.id;
      }
      final identity = await (widget.database.select(widget.database.appSettings)
        ..where((table) => table.key.equals('launcher_identity'))).getSingleOrNull();
      if (identity != null) {
        try {
          await const MethodChannel('pakeeza/app_identity').invokeMethod<bool>(
            'setLauncher',
            {'alias': identity.value},
          );
        } catch (_) {
          // The database restore remains successful even if launcher refresh is unavailable.
        }
      }
      if (mounted) _message('Backup imported successfully. Your device now contains the restored data.');
    } catch (error) {
      if (mounted) _message('Could not import backup: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Backup & restore')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.devices, size: 34),
            SizedBox(height: 12),
            Text('Move your restaurant data between devices', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            SizedBox(height: 6),
            Text('Create an offline backup file, send it using WhatsApp, Bluetooth, USB or any file-sharing app, then import it on your other device.'),
          ]),
        ),
        const SizedBox(height: 18),
        Card(child: ListTile(
          leading: const Icon(Icons.upload_file),
          title: const Text('Export app data', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('Create a portable JSON backup of restaurant profiles, dishes, categories, menus, history and settings.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _working ? null : _exportBackup,
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.download),
          title: const Text('Import app data', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('Choose a backup file received from another device. Existing data will be replaced.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _working ? null : _importBackup,
        )),
        if (_working) const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(child: CircularProgressIndicator()),
        ),
        const SizedBox(height: 12),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.info_outline),
          title: Text('Important'),
          subtitle: Text('Keep backup files in a safe place. Importing a backup replaces the current local database. Both devices work offline; no account or cloud storage is required.'),
        ),
      ],
    ),
  );
}
