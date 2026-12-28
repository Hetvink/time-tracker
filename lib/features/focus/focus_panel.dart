import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/ui_kit.dart';
import 'focus_timer.dart';

/// "24:09" – minutes and seconds only.
String formatCountdown(Duration d) {
  // Round up so a fresh 25-minute round reads 25:00, not 24:59.
  final s = (d.inMilliseconds / 1000).ceil();
  return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
}

Future<void> showFocusTimer(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) =>
      const Dialog(child: SizedBox(width: 400, child: FocusPanel())),
);

class FocusPanel extends StatelessWidget {
  const FocusPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<FocusTimer>();
    final rest = t.phase == FocusPhase.rest;
    final color = rest ? AppColors.warning : AppColors.primary;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Focus timer', style: context.text.headlineSmall),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const AppIcon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ProgressRing(
            size: 210,
            stroke: 10,
            color: color,
            progress: t.isIdle ? 0 : t.progress,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatCountdown(t.left),
                  style: AppTheme.figures(size: 58, color: context.colors.text),
                ),
                Text(
                  switch (t.phase) {
                    _ when t.isPaused => 'Paused',
                    FocusPhase.idle => 'Ready',
                    FocusPhase.focus => 'Focus',
                    FocusPhase.rest => 'Rest',
                  },
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (t.isIdle) ...[
            _Stepper(
              label: 'Focus',
              minutes: t.focusMinutes,
              min: 5,
              max: 90,
              onChanged: (v) => t.setLengths(focus: v),
            ),
            _Stepper(
              label: 'Rest',
              minutes: t.restMinutes,
              min: 5,
              max: 30,
              onChanged: (v) => t.setLengths(rest: v),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Start focus',
              icon: Icons.play_arrow_rounded,
              expand: true,
              onPressed: t.start,
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: t.isPaused ? 'Resume' : 'Pause',
                    icon: t.isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    expand: true,
                    onPressed: t.isPaused ? t.resume : t.pause,
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: t.skip,
                  child: Text(rest ? 'Skip rest' : 'Rest now'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: t.stop, child: const Text('Stop')),
              ],
            ),
          const SizedBox(height: 16),
          Text(
            t.completedToday == 0
                ? 'No rounds finished today. Your tracked hours are not affected by this timer.'
                : '${t.completedToday} round${t.completedToday == 1 ? '' : 's'} finished today',
            style: context.text.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final int minutes;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.label,
    required this.minutes,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: context.text.bodyLarge)),
      IconButton(
        tooltip: '$label 5 minutes shorter',
        onPressed: minutes <= min ? null : () => onChanged(minutes - 5),
        icon: const AppIcon(Icons.chevron_left_rounded),
      ),
      SizedBox(
        width: 62,
        child: Text(
          '$minutes min',
          textAlign: TextAlign.center,
          style: context.text.labelLarge,
        ),
      ),
      IconButton(
        tooltip: '$label 5 minutes longer',
        onPressed: minutes >= max ? null : () => onChanged(minutes + 5),
        icon: const AppIcon(Icons.chevron_right_rounded),
      ),
    ],
  );
}
