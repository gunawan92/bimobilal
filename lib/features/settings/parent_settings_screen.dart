import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/app_localizations.dart';
import '../../app/application_preferences.dart';
import '../../design_system/kids_components.dart';
import '../../design_system/brand_logo.dart';
import '../../design_system/kids_design_tokens.dart';

const applicationVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0+1');

final class AdultGateQuestion {
  const AdultGateQuestion({required this.first, required this.second, required this.operation});
  final int first;
  final int second;
  final String operation;
  int get answer => operation == '×' ? first * second : first + second;
  String get prompt => '$first $operation $second = ?';
}

AdultGateQuestion randomAdultGateQuestion([Random? random]) {
  final source = random ?? Random();
  final first = source.nextInt(8) + 2;
  final second = source.nextInt(8) + 2;
  final multiplication = source.nextBool();
  return AdultGateQuestion(first: first, second: second, operation: multiplication ? '×' : '+');
}

class ParentSettingsScreen extends StatefulWidget {
  const ParentSettingsScreen({super.key, this.initialQuestion});
  final AdultGateQuestion? initialQuestion;

  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  late AdultGateQuestion _question;
  final _answerController = TextEditingController();
  bool _unlocked = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _question = widget.initialQuestion ?? randomAdultGateQuestion();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Row(children: [const BrandLogo(height: 34), const SizedBox(width: KidsDesignTokens.spaceSmall), Text(strings.parentSettings)])),
      body: SafeArea(child: _unlocked ? _SettingsContent(strings: strings) : _GateContent(question: _question, answerController: _answerController, failed: _failed, onCheck: _checkAnswer)),
    );
  }

  void _checkAnswer() {
    final answer = int.tryParse(_answerController.text.trim());
    if (answer == _question.answer) {
      setState(() {
        _unlocked = true;
        _failed = false;
      });
      return;
    }
    _answerController.clear();
    setState(() {
      _question = randomAdultGateQuestion();
      _failed = true;
    });
  }
}

class _GateContent extends StatelessWidget {
  const _GateContent({required this.question, required this.answerController, required this.failed, required this.onCheck});
  final AdultGateQuestion question;
  final TextEditingController answerController;
  final bool failed;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Center(child: SingleChildScrollView(padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Card(child: Padding(padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge), child: Column(children: [const Icon(Icons.lock_outline_rounded, size: 64, color: KidsDesignTokens.primary), const SizedBox(height: KidsDesignTokens.spaceMedium), Text(strings.adultCheck, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center), Text(strings.adultCheckHint, textAlign: TextAlign.center), const SizedBox(height: KidsDesignTokens.spaceLarge), Text(question.prompt, style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: KidsDesignTokens.spaceMedium), TextField(controller: answerController, autofocus: true, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: InputDecoration(labelText: strings.check, border: OutlineInputBorder(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)))), const SizedBox(height: KidsDesignTokens.spaceMedium), KidsPrimaryButton(label: strings.check, icon: Icons.lock_open_outlined, onPressed: onCheck), if (failed) Padding(padding: const EdgeInsets.only(top: KidsDesignTokens.spaceSmall), child: Text(strings.wrongAnswer, style: TextStyle(color: Theme.of(context).colorScheme.error)))]))))));
  }
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({required this.strings});
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final preferences = AppPreferencesScope.of(context);
    return SingleChildScrollView(padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _PreferenceCard(child: Column(children: [
        ListTile(leading: const Icon(Icons.language_rounded), title: Text(strings.language), trailing: DropdownButton<AppLanguage>(value: preferences.value.language, underline: const SizedBox.shrink(), items: [DropdownMenuItem(value: AppLanguage.english, child: Text(strings.english)), DropdownMenuItem(value: AppLanguage.indonesian, child: Text(strings.indonesian))], onChanged: (value) { if (value != null) preferences.update(language: value); })),
        ConstrainedBox(constraints: const BoxConstraints(minHeight: KidsDesignTokens.minTouchTarget), child: SwitchListTile(title: Text(strings.music), secondary: const Icon(Icons.music_note_rounded), value: preferences.value.musicEnabled, onChanged: (value) => preferences.update(musicEnabled: value))),
        ConstrainedBox(constraints: const BoxConstraints(minHeight: KidsDesignTokens.minTouchTarget), child: SwitchListTile(title: Text(strings.soundEffects), secondary: const Icon(Icons.volume_up_rounded), value: preferences.value.soundEffectsEnabled, onChanged: (value) => preferences.update(soundEffectsEnabled: value))),
        Padding(padding: const EdgeInsets.all(KidsDesignTokens.spaceMedium), child: Text(strings.audioInactive, style: Theme.of(context).textTheme.bodyMedium)),
      ])),
      const SizedBox(height: KidsDesignTokens.spaceMedium),
      _PreferenceCard(child: ListTile(leading: const Icon(Icons.auto_awesome_rounded, color: KidsDesignTokens.accent), title: Text(strings.collectionInfo), subtitle: Text(strings.collectionDescription))),
      const SizedBox(height: KidsDesignTokens.spaceMedium),
      _PreferenceCard(child: ListTile(leading: const BrandLogo(height: 48), title: Text(strings.productName), subtitle: Text('${strings.aboutDescription} · ${strings.version} $applicationVersion'))),
    ]))));
  }
}

class _PreferenceCard extends StatelessWidget {
  const _PreferenceCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(child: child);
}
