import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_config.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import 'game_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final GameResult result;

  void _playAgain(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            GameScreen(mode: result.mode, difficulty: result.difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = result;
    return Scaffold(
      body: GradientBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          r.mode.isTimed ? "Time's up!" : 'Practice complete',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        Text(
                          '${r.mode.label} · ${r.difficulty.label}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (r.isNewHighScore) const _NewHighScoreBanner(),
                        _ScoreCard(score: r.score),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.1,
                          children: [
                            _Stat(
                              Icons.emoji_events_rounded,
                              'Personal best',
                              r.mode.isTimed ? '${r.bestScore}' : '—',
                              AppTheme.accent,
                            ),
                            _Stat(
                              Icons.quiz_rounded,
                              'Answered',
                              '${r.total}',
                              theme.colorScheme.primary,
                            ),
                            _Stat(
                              Icons.check_circle_rounded,
                              'Correct',
                              '${r.correct}',
                              AppTheme.correct,
                            ),
                            _Stat(
                              Icons.cancel_rounded,
                              'Incorrect',
                              '${r.wrong}',
                              AppTheme.wrong,
                            ),
                            _Stat(
                              Icons.percent_rounded,
                              'Accuracy',
                              '${r.accuracy.toStringAsFixed(r.accuracy % 1 == 0 ? 0 : 1)}%',
                              Colors.blue,
                            ),
                            _Stat(
                              Icons.local_fire_department_rounded,
                              'Best streak',
                              '${r.bestStreak}',
                              const Color(0xFFFF5A1F),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => _playAgain(context),
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Play Again'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('Home'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (r.isNewHighScore)
              const Positioned.fill(child: IgnorePointer(child: _Confetti())),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        gradient: AppTheme.logoGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C5CFF).withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'FINAL SCORE',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              '${v.round()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 64,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewHighScoreBanner extends StatelessWidget {
  const _NewHighScoreBanner();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: AppTheme.accent,
              size: 34,
            ),
            const SizedBox(width: 8),
            Text(
              'New High Score!',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppTheme.accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.label, this.value, this.color);

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    child: Text(value, style: theme.textTheme.titleLarge),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightweight programmatic confetti burst for new high scores.
class _Confetti extends StatefulWidget {
  const _Confetti();

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();
  final _pieces = List.generate(60, (i) => _Piece(Random(i)));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          CustomPaint(painter: _ConfettiPainter(_pieces, _c.value)),
    );
  }
}

class _Piece {
  _Piece(Random r)
    : x = r.nextDouble(),
      speed = 0.6 + r.nextDouble() * 0.6,
      drift = (r.nextDouble() - 0.5) * 0.3,
      spin = r.nextDouble() * 8,
      size = 6 + r.nextDouble() * 6,
      color = _colors[r.nextInt(_colors.length)];

  static const _colors = [
    Color(0xFF7C5CFF),
    Color(0xFFE0479E),
    Color(0xFFFF8A3D),
    Color(0xFF22C55E),
    Color(0xFF3B82F6),
    Color(0xFFFACC15),
  ];

  final double x, speed, drift, spin, size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final fade = t > 0.75 ? (1 - t) / 0.25 : 1.0;
    for (final p in pieces) {
      final y = -20 + (size.height + 40) * (t * p.speed);
      final x = size.width * (p.x + p.drift * t);
      paint.color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * t * pi)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.5,
            ),
            const Radius.circular(2),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
