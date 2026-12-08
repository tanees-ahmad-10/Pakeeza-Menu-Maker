import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import '../features/dashboard/presentation/home_shell.dart';

class PakeezaMenuMakerApp extends StatelessWidget {
  const PakeezaMenuMakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pakeeza Menu Maker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
