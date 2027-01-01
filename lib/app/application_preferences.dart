import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../features/coloring_engine/data/local_storage_repository.dart';

enum AppLanguage { english, indonesian }

final class AppPreferences {
  const AppPreferences({this.language = AppLanguage.english, this.musicEnabled = true, this.soundEffectsEnabled = true});

  final AppLanguage language;
  final bool musicEnabled;
  final bool soundEffectsEnabled;

  AppPreferences copyWith({AppLanguage? language, bool? musicEnabled, bool? soundEffectsEnabled}) => AppPreferences(language: language ?? this.language, musicEnabled: musicEnabled ?? this.musicEnabled, soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled);

  Map<String, dynamic> toJson() => {'schemaVersion': 1, 'language': language.name, 'musicEnabled': musicEnabled, 'soundEffectsEnabled': soundEffectsEnabled};

  static AppPreferences fromJson(String raw) {
    final value = jsonDecode(raw);
    if (value is! Map<String, dynamic> || value['schemaVersion'] != 1) throw const FormatException('Preferences are unsupported.');
    final language = AppLanguage.values.where((item) => item.name == value['language']).firstOrNull ?? AppLanguage.english;
    return AppPreferences(language: language, musicEnabled: value['musicEnabled'] is bool ? value['musicEnabled'] as bool : true, soundEffectsEnabled: value['soundEffectsEnabled'] is bool ? value['soundEffectsEnabled'] as bool : true);
  }
}

final class AppPreferencesController extends ChangeNotifier {
  AppPreferencesController({required this.repository});
  final LocalStorageRepository repository;
  static const storageKey = 'app_preferences';
  AppPreferences _value = const AppPreferences();
  bool _loaded = false;

  AppPreferences get value => _value;
  bool get loaded => _loaded;

  Future<void> load() async {
    try {
      final raw = await repository.read(storageKey);
      if (raw != null) _value = AppPreferences.fromJson(raw);
    } on Object {
      _value = const AppPreferences();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> update({AppLanguage? language, bool? musicEnabled, bool? soundEffectsEnabled}) async {
    _value = _value.copyWith(language: language, musicEnabled: musicEnabled, soundEffectsEnabled: soundEffectsEnabled);
    notifyListeners();
    await repository.writeAtomically(storageKey, jsonEncode(_value.toJson()));
  }
}

final class AppPreferencesScope extends InheritedNotifier<AppPreferencesController> {
  const AppPreferencesScope({super.key, required AppPreferencesController controller, required super.child}) : super(notifier: controller);

  static AppPreferencesController? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppPreferencesScope>()?.notifier;

  static AppPreferencesController of(BuildContext context) => maybeOf(context)!;
}
