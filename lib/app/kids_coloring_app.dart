import 'package:flutter/material.dart';

import '../design_system/kids_design_tokens.dart';
import '../features/home/home_screen.dart';
import '../features/coloring_engine/data/platform_local_storage.dart';
import 'application_preferences.dart';

class KidsColoringApp extends StatefulWidget {
  const KidsColoringApp({super.key});

  @override
  State<KidsColoringApp> createState() => _KidsColoringAppState();
}

class _KidsColoringAppState extends State<KidsColoringApp> {
  late final AppPreferencesController _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = AppPreferencesController(repository: createPlatformLocalStorageRepository())..load();
  }

  @override
  void dispose() {
    _preferences.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPreferencesScope(controller: _preferences, child: MaterialApp(title: 'Bimo & Bilal — Coloring Book', theme: KidsDesignTheme.light(), home: const HomeScreen()));
}
