import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_config.dart';
import '../models/question.dart';
import '../services/game_feedback.dart';
import '../services/question_generator.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/answer_button.dart';
import '../widgets/gradient_background.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.mode, required this.difficulty});

  final GameMode mode;
  final Difficulty difficulty;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  static const correctPoints = 10;
  static const wrongPenalty = 5;

  final _generator = QuestionGenerator();
  final _stopwatch = Stopwatch();
  Timer? _ticker;
  Timer? _advanceTimer;
  Timer? _countdownTimer;

  late Question _question;
  int _questionNo = 0;
  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _correct = 0;
  int _wrong = 0;
  int? _selected;
  bool _paused = false;
  bool _finished = false;
  int _deltaKey = 0;
  bool _lastCorrect = true;
  int _lastDelta = 0;

  /// 3, 2, 1 before a timed game starts; 0 means "playing".
  int _countdown = 0;
  int _lastWarnSecond = -1;

  int get _totalMs => (widget.mode.seconds ?? 0) * 1000;
  int get _remainingMs => max(0, _totalMs - _stopwatch.elapsedMilliseconds);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _question = _generator.generate(widget.difficulty);
    _begin();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _advanceTimer?.cancel();
    _countdownTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !_paused && !_finished) {
      _pause();
    }
  }

  /// Timed games start with a 3-2-1 countdown; practice starts right away.
  void _begin() {
    if (widget.mode.isTimed) {
      _countdown = 3;
      _runCountdown();
    }
  }

  void _runCountdown() {
    _countdownTimer?.cancel();
    GameFeedback.tick();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _paused) {
        t.cancel();
        return;
      }
      if (_countdown > 1) {
        setState(() => _countdown--);
        GameFeedback.tick();
      } else {
        t.cancel();
        setState(() => _countdown = 0);
        GameFeedback.go();
        _startClock();
      }
    });
  }

  void _startClock() {
    if (!widget.mode.isTimed) return;
    _stopwatch.start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _finished || _paused) return;
    if (_remainingMs <= 0) {
      _finish();
    } else {
      // A warning beep once per second during the last 5 seconds.
      final seconds = (_remainingMs / 1000).ceil();
      if (seconds <= 5 && seconds != _lastWarnSecond) {
        _lastWarnSecond = seconds;
        GameFeedback.tick();
      }
      setState(() {});
    }
  }

  void _pause() {
    if (_finished || _paused) return;
    _stopwatch.stop();
    _ticker?.cancel();
    _countdownTimer?.cancel();
    setState(() => _paused = true);
  }

  void _resume() {
    if (_finished || !_paused) return;
    setState(() => _paused = false);
    _countdown > 0 ? _runCountdown() : _startClock();
  }

  void _restart() {
    _ticker?.cancel();
    _advanceTimer?.cancel();
    _countdownTimer?.cancel();
    _stopwatch
      ..stop()
      ..reset();
    setState(() {
      _question = _generator.generate(widget.difficulty);
      _questionNo++;
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _correct = 0;
      _wrong = 0;
      _selected = null;
      _paused = false;
      _finished = false;
      _lastWarnSecond = -1;
    });
    _begin();
  }

  void _quit() {
    _finished = true;
    _ticker?.cancel();
    _advanceTimer?.cancel();
    _countdownTimer?.cancel();
    Navigator.of(context).pop();
  }

  void _answer(int index) {
    if (_selected != null || _paused || _finished || _countdown > 0) return;
    final ok = index == _question.correctIndex;
    setState(() {
      final before = _score;
      _selected = index;
      _lastCorrect = ok;
      _deltaKey++;
      if (ok) {
        _score += correctPoints;
        _correct++;
        _streak++;
        _bestStreak = max(_bestStreak, _streak);
      } else {
        _score = max(0, _score - wrongPenalty);
        _wrong++;
        _streak = 0;
      }
      _lastDelta = _score - before;
    });
    ok ? GameFeedback.correct() : GameFeedback.wrong();
    _advanceTimer = Timer(
      Duration(milliseconds: ok ? 350 : 700),
      _nextQuestion,
    );
  }

  void _nextQuestion() {
    if (!mounted || _finished) return;
    setState(() {
      _question = _generator.generate(widget.difficulty, score: _score);
      _questionNo++;
      _selected = null;
    });
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _ticker?.cancel();
    _advanceTimer?.cancel();
    _countdownTimer?.cancel();
    _stopwatch.stop();
    final storage = StorageService.instance;
    final isNew = await storage.submitScore(
      widget.mode,
      widget.difficulty,
      _score,
    );
    final best = widget.mode.isTimed
        ? storage.highScore(widget.mode, widget.difficulty)
        : _score;
    GameFeedback.finish();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          result: GameResult(
            mode: widget.mode,
            difficulty: widget.difficulty,
            score: _score,
            bestScore: best,
            correct: _correct,
            wrong: _wrong,
            bestStreak: _bestStreak,
            isNewHighScore: isNew,
          ),
        ),
      ),
    );
  }

  AnswerState _stateFor(int i) {
    if (_selected == null) return AnswerState.idle;
    if (i == _question.correctIndex) return AnswerState.correct;
    if (i == _selected) return AnswerState.wrong;
    return AnswerState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _finished) return;
        _paused ? _resume() : _pause();
      },
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Column(
                        children: [
                          _topBar(context),
                          const SizedBox(height: 14),
                          _timerBar(context),
                          const SizedBox(height: 14),
                          _statsRow(context),
                          Expanded(flex: 5, child: _questionCard(context)),
                          Expanded(flex: 6, child: _answerGrid()),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_countdown > 0) _countdownOverlay(context),
                if (_paused) _pauseOverlay(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: 'Pause',
          onPressed: _pause,
          icon: const Icon(Icons.pause_rounded),
        ),
        Expanded(
          child: Column(
            children: [
              Text(widget.mode.label, style: theme.textTheme.titleMedium),
              Text(
                widget.difficulty.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (widget.mode.isTimed)
          const SizedBox(width: 48)
        else
          IconButton.filledTonal(
            tooltip: 'Finish practice',
            onPressed: _finish,
            icon: const Icon(Icons.flag_rounded),
          ),
      ],
    );
  }

  Widget _timerBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!widget.mode.isTimed) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.all_inclusive_rounded, color: scheme.primary),
          const SizedBox(width: 8),
          Text(
            'Unlimited time',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      );
    }
    final remaining = _remainingMs;
    final seconds = (remaining / 1000).ceil();
    final low = seconds <= 5;
    final color = low ? AppTheme.wrong : scheme.primary;
    return Row(
      children: [
        Icon(Icons.timer_rounded, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: remaining / _totalMs,
              minHeight: 12,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 44,
          child: Text(
            '${seconds}s',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatChip(
            icon: Icons.star_rounded,
            label: 'Score',
            value: '$_score',
            iconColor: AppTheme.accent,
            overlay: _selected == null
                ? null
                : _DeltaText(
                    key: ValueKey(_deltaKey),
                    // Show the real change: a wrong answer at score 0
                    // takes nothing away, so say "Miss" instead of "−5".
                    text: _lastDelta > 0
                        ? '+$_lastDelta'
                        : _lastDelta < 0
                        ? '−${-_lastDelta}'
                        : 'Miss',
                    color: _lastCorrect ? AppTheme.correct : AppTheme.wrong,
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatChip(
            icon: Icons.local_fire_department_rounded,
            label: 'Streak',
            value: '$_streak',
            iconColor: _streak >= 3 ? const Color(0xFFFF5A1F) : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _questionCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = _selected == null
        ? Colors.transparent
        : (_lastCorrect ? AppTheme.correct : AppTheme.wrong);
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: borderColor, width: 3),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.15),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: Column(
            key: ValueKey(_questionNo),
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                child: Text(
                  _question.text,
                  style: Theme.of(
                    context,
                  ).textTheme.displayLarge?.copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '= ?',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _answerGrid() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: Column(
          children: [
            for (var row = 0; row < 2; row++)
              Expanded(
                child: Row(
                  children: [
                    for (var col = 0; col < 2; col++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: AnswerButton(
                            key: ValueKey('$_questionNo-${row * 2 + col}'),
                            value: _question.options[row * 2 + col],
                            state: _stateFor(row * 2 + col),
                            onTap: () => _answer(row * 2 + col),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Covers the board (so nobody reads the first question early) and
  /// shows a big animated 3, 2, 1.
  Widget _countdownOverlay(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppTheme.background(theme.brightness),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Get ready!', style: theme.textTheme.headlineMedium),
            Text(
              '${widget.mode.label} · ${widget.difficulty.label}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TweenAnimationBuilder<double>(
              key: ValueKey(_countdown),
              tween: Tween(begin: 1.6, end: 1),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: ((1.6 - scale) / 0.6).clamp(0.0, 1.0),
                  child: child,
                ),
              ),
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (r) => AppTheme.logoGradient.createShader(r),
                child: Text(
                  '$_countdown',
                  style: const TextStyle(
                    fontSize: 140,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pauseOverlay(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.55),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Material(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(28),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.pause_circle_filled_rounded,
                        size: 56,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Paused',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium,
                      ),
                      Text(
                        'Score $_score · Streak $_streak',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _resume,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Resume'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _restart,
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Restart'),
                      ),
                      if (!widget.mode.isTimed) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _finish,
                          icon: const Icon(Icons.flag_rounded),
                          label: const Text('Finish & see results'),
                        ),
                      ],
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: _quit,
                        icon: const Icon(Icons.home_rounded),
                        label: const Text('Quit to home'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.overlay,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelMedium),
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(height: 1.1),
                  ),
                ],
              ),
            ),
            ?overlay,
          ],
        ),
      ),
    );
  }
}

class _DeltaText extends StatelessWidget {
  const _DeltaText({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: 1 - t * 0.6,
        child: Transform.translate(offset: Offset(0, -10 * t), child: child),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
