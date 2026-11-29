import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AnswerState { idle, correct, wrong, dimmed }

class AnswerButton extends StatelessWidget {
  const AnswerButton({
    super.key,
    required this.value,
    required this.state,
    required this.onTap,
  });

  final int value;
  final AnswerState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleColor = isDark ? scheme.surfaceContainerHigh : Colors.white;

    final (Color bg, Color fg) = switch (state) {
      AnswerState.correct => (AppTheme.correct, Colors.white),
      AnswerState.wrong => (AppTheme.wrong, Colors.white),
      _ => (idleColor, scheme.onSurface),
    };
    final radius = BorderRadius.circular(24);

    return Semantics(
      button: true,
      label: 'Answer $value',
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: state == AnswerState.dimmed ? 0.45 : 1,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutBack,
          scale: switch (state) {
            AnswerState.correct => 1.04,
            AnswerState.wrong => 0.94,
            _ => 1,
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              border: Border.all(
                color: state == AnswerState.idle
                    ? scheme.primary.withValues(alpha: 0.18)
                    : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (state == AnswerState.idle ? scheme.primary : bg)
                      .withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTap: state == AnswerState.idle ? onTap : null,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: FittedBox(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (state == AnswerState.correct) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (state == AnswerState.wrong) ...[
                            const Icon(
                              Icons.cancel_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            '$value',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: fg,
                            ),
                          ),
                        ],
                      ),
                    ),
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
