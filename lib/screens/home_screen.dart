import 'package:flutter/material.dart';

import '../models/game_config.dart';
import '../services/game_feedback.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService.instance;
  late GameMode _mode = _storage.lastMode;
  late Difficulty _difficulty = _storage.lastDifficulty;

  @override
  void initState() {
    super.initState();
    // First launch: show the rules once the home screen has been drawn.
    if (!_storage.tutorialSeen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openHowToPlay();
      });
    }
  }

  void _openHowToPlay() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const HowToPlayScreen()));
  }

  void _play() {
    GameFeedback.tap();
    _storage.setLastSelection(_mode, _difficulty);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(mode: _mode, difficulty: _difficulty),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'How to play',
                          onPressed: _openHowToPlay,
                          icon: const Icon(Icons.help_outline_rounded),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Settings',
                          onPressed: _openSettings,
                          icon: const Icon(Icons.settings_rounded),
                        ),
                      ],
                    ),
                    const _Logo(),
                    const SizedBox(height: 24),
                    _SectionLabel('Game mode'),
                    for (final m in GameMode.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ModeTile(
                          mode: m,
                          selected: m == _mode,
                          onTap: () => setState(() => _mode = m),
                        ),
                      ),
                    const SizedBox(height: 8),
                    _SectionLabel('Difficulty'),
                    SegmentedButton<Difficulty>(
                      showSelectedIcon: false,
                      segments: [
                        for (final d in Difficulty.values)
                          ButtonSegment(value: d, label: Text(d.label)),
                      ],
                      selected: {_difficulty},
                      onSelectionChanged: (s) =>
                          setState(() => _difficulty = s.first),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _difficulty.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    ListenableBuilder(
                      listenable: _storage,
                      builder: (context, _) => _HighScoreCard(
                        mode: _mode,
                        difficulty: _difficulty,
                        score: _storage.highScore(_mode, _difficulty),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _play,
                      icon: const Icon(Icons.play_arrow_rounded, size: 30),
                      label: const Text('PLAY'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(64),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Developed by anishxtech',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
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

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            gradient: AppTheme.logoGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE0479E).withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '+ −\n× ÷',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                height: 1.1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) => AppTheme.logoGradient.createShader(r),
          child: const Text(
            'MATH RUSH',
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        Text(
          'Train your brain. Beat the clock.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final GameMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(20);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: selected
              ? scheme.primaryContainer
              : scheme.surface.withValues(alpha: 0.7),
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: selected
                        ? scheme.primary
                        : scheme.secondaryContainer,
                    child: Icon(
                      mode.icon,
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mode.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          mode.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? scheme.primary : scheme.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HighScoreCard extends StatelessWidget {
  const _HighScoreCard({
    required this.mode,
    required this.difficulty,
    required this.score,
  });

  final GameMode mode;
  final Difficulty difficulty;
  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              color: AppTheme.accent,
              size: 36,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Personal best', style: theme.textTheme.labelLarge),
                  Text(
                    mode.isTimed
                        ? '${mode.label} · ${difficulty.label}'
                        : 'Practice mode has no high score',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (mode.isTimed)
              Text(
                '$score',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
