import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const version = '1.0.1';

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: AppTheme.wrong),
        title: const Text('Reset high scores?'),
        content: const Text(
          'All personal best scores for every mode and difficulty will be '
          'permanently erased.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.wrong,
              minimumSize: const Size(64, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.instance.resetHighScores();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('High scores have been reset')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Settings')),
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListenableBuilder(
                listenable: storage,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 64, 20, 24),
                  children: [
                    _Section(
                      title: 'Feedback',
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.volume_up_rounded),
                          title: const Text('Sound'),
                          subtitle: const Text('Play sounds on answers'),
                          value: storage.soundEnabled,
                          onChanged: storage.setSoundEnabled,
                        ),
                        SwitchListTile(
                          secondary: const Icon(Icons.vibration_rounded),
                          title: const Text('Vibration'),
                          subtitle: const Text('Haptic feedback on answers'),
                          value: storage.vibrationEnabled,
                          onChanged: storage.setVibrationEnabled,
                        ),
                      ],
                    ),
                    _Section(
                      title: 'Theme',
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: Icon(Icons.brightness_auto_rounded),
                                label: Text('System'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode_rounded),
                                label: Text('Light'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode_rounded),
                                label: Text('Dark'),
                              ),
                            ],
                            selected: {storage.themeMode},
                            onSelectionChanged: (s) =>
                                storage.setThemeMode(s.first),
                          ),
                        ),
                      ],
                    ),
                    _Section(
                      title: 'Data',
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.restart_alt_rounded,
                            color: AppTheme.wrong,
                          ),
                          title: const Text('Reset high scores'),
                          subtitle: const Text('Erase all personal bests'),
                          onTap: () => _confirmReset(context),
                        ),
                      ],
                    ),
                    _Section(
                      title: 'About',
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Math Rush',
                                style: theme.textTheme.titleLarge,
                              ),
                              Text(
                                'Version $version · by anishxtech',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Sharpen your mental arithmetic with fast, '
                                'time-based challenges. Works fully offline '
                                '— no ads, no accounts.',
                              ),
                            ],
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined),
                          title: const Text('Privacy'),
                          subtitle: const Text('No data collected'),
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              icon: const Icon(Icons.privacy_tip_outlined),
                              title: const Text('Your privacy'),
                              content: const Text(
                                'Math Rush collects no personal data and works '
                                'fully offline. High scores and settings are '
                                'saved only on this device and are removed '
                                'when you uninstall the app.\n\n'
                                'Full policy: anishxtech.github.io/MATH-RUSH/'
                                'privacy-policy.html',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.info_outline_rounded),
                          title: const Text('Licenses'),
                          onTap: () => showAboutDialog(
                            context: context,
                            applicationName: 'Math Rush',
                            applicationVersion: version,
                            applicationLegalese: '© anishxtech',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
