import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';

/// Explains the rules. Shown automatically on first launch and from the
/// help button on the home screen.
class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  static const _rules = [
    _Rule(
      Icons.check_circle_rounded,
      AppTheme.correct,
      '+10 points',
      'for every correct answer.',
    ),
    _Rule(
      Icons.cancel_rounded,
      AppTheme.wrong,
      '−5 points',
      'for a wrong answer. Your score never goes below 0.',
    ),
    _Rule(
      Icons.local_fire_department_rounded,
      Color(0xFFFF5A1F),
      'Build a streak',
      'Answer correctly in a row and beat your best streak.',
    ),
    _Rule(
      Icons.timer_rounded,
      AppTheme.seed,
      'Beat the clock',
      'Quick Play gives you 30 seconds, Time Challenge 60. '
          'Practice has no timer.',
    ),
    _Rule(
      Icons.trending_up_rounded,
      AppTheme.accent,
      'It gets harder',
      'Numbers grow as your score rises. Pick Easy, Medium or Hard.',
    ),
    _Rule(
      Icons.pause_circle_rounded,
      Colors.blue,
      'Pause any time',
      'Tap pause or press back. The game also pauses if you leave the app.',
    ),
  ];

  Future<void> _close(BuildContext context) async {
    await StorageService.instance.markTutorialSeen();
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      // Mark as seen even when the user leaves with the back button.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) StorageService.instance.markTutorialSeen();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(title: const Text('How to play')),
        body: GradientBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 64, 20, 12),
                        children: [
                          Text(
                            'Solve as many questions as you can. '
                            'Tap the right answer out of four.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          for (final r in _rules)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor: r.color.withValues(
                                      alpha: 0.15,
                                    ),
                                    child: Icon(r.icon, color: r.color),
                                  ),
                                  title: Text(
                                    r.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  subtitle: Text(r.text),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: FilledButton.icon(
                        onPressed: () => _close(context),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text("Got it, let's play!"),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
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

class _Rule {
  const _Rule(this.icon, this.color, this.title, this.text);

  final IconData icon;
  final Color color;
  final String title;
  final String text;
}
