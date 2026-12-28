import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';
import 'package:time_trak/features/insights/data/insights.dart';
import 'package:time_trak/features/insights/presentation/day_spans.dart';
import 'package:time_trak/features/workspace/workspace_prefs.dart';

/// Today on the 24-hour dial, next to the facts of the day.
class HomeHero extends StatelessWidget {
  final Insights? insights;
  final Duration goal;
  const HomeHero({super.key, required this.insights, required this.goal});

  @override
  Widget build(BuildContext context) {
    // Only the hero ticks each second while a session is live.
    return Ticking(active: insights?.isWorkingNow ?? false, builder: _build);
  }

  Widget _build(BuildContext context) {
    final i = insights;
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final workspace = context.watch<WorkspacePrefs>();
    final live = i?.liveSession;
    final stale = live?.isStale ?? false;
    final onBreak = !stale && (live?.onBreak ?? false);
    final running = live != null && !stale && !onBreak;

    // Today's work, advanced live while a session runs.
    final sinceLoad = i == null ? Duration.zero : now.difference(i.computedAt);
    var worked = i?.daily[today] ?? Duration.zero;
    if (running) worked += sinceLoad;

    final day = i?.sliceDay(today);
    final sessions = day?.sessionsInRange ?? const <SessionInfo>[];
    final firstIn = sessions.isEmpty
        ? null
        : sessions.last.start.isBefore(today)
        ? today
        : sessions.last.start;
    var breaks = day?.breakTotal ?? Duration.zero;
    if (onBreak) breaks += sinceLoad;
    final remaining = goal - worked;
    final streak = i?.streakOver(workspace.workdays) ?? 0;
    final expected = goal > Duration.zero && workspace.isWorkday(today);

    final (status, detail, color) = switch (live) {
      null when worked > Duration.zero => (
        'Finished for now',
        'Last session ended at ${formatTime(sessions.first.end)}.',
        AppColors.idle,
      ),
      null => (
        'Not tracking',
        'Check in from the desktop app to start your day.',
        AppColors.idle,
      ),
      _ when stale => (
        'Tracker is offline',
        'Last heard from at ${formatTime(live.end)}. Time after that is not counted yet.',
        AppColors.danger,
      ),
      _ when onBreak => (
        'On a break',
        'Since ${formatTime(live.breaks.last.start)}.',
        AppColors.warning,
      ),
      _ => (
        'Working',
        'This session started at ${formatTime(live.start)}.',
        AppColors.primary,
      ),
    };

    final spans = [
      if (i != null) ...daySpans(i, today),
      if (live != null && !stale && i != null)
        DaySpan(
          i.computedAt,
          now,
          onBreak ? AppColors.warning : AppColors.primary,
        ),
    ];

    final dial = StationDial(
      day: today,
      spans: spans,
      size: context.isPhone ? 270 : 316,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Worked today', style: context.text.bodySmall),
          Text(
            i == null ? '–:––' : _clock(worked),
            style: AppTheme.figures(
              size: context.isPhone ? 54 : 64,
              color: context.colors.text,
            ),
          ),
          Text(
            goal == Duration.zero
                ? ''
                : '${(worked.inSeconds / goal.inSeconds * 100).round()}% of ${formatHm(goal)}',
            style: context.text.bodySmall,
          ),
        ],
      ),
    );

    final facts = <(String, String)>[
      ('First in', formatTime(firstIn)),
      ('Breaks', formatHm(breaks)),
      if (expected)
        remaining <= Duration.zero
            ? ('Daily goal', 'Reached')
            : running
            ? ('Goal reached at', formatTime(now.add(remaining)))
            : ('Left to goal', formatHm(remaining)),
      ('Streak', streak == 1 ? '1 day' : '$streak days'),
    ];

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (running || onBreak)
              PulseDot(color: color, size: 11)
            else
              Container(
                width: 11,
                height: 11,
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                status,
                style: context.text.displayLarge?.copyWith(
                  fontSize: context.isPhone ? 34 : 44,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          i == null ? 'Loading your day…' : detail,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        const SizedBox(height: 18),
        for (final (label, value) in facts) ...[
          Divider(height: 1, color: context.colors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
                Text(
                  i == null ? '–' : value,
                  style: AppTheme.figures(size: 24, color: context.colors.text),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    return SurfaceCard(
      padding: EdgeInsets.all(context.isPhone ? 18 : 32),
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth < 680
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: dial),
                  const SizedBox(height: 20),
                  info,
                ],
              )
            : Row(
                children: [
                  dial,
                  SizedBox(width: c.maxWidth < 900 ? 36 : 64),
                  Expanded(child: info),
                ],
              ),
      ),
    );
  }

  static String _clock(Duration d) =>
      '${d.inHours}:${d.inMinutes.remainder(60).toString().padLeft(2, '0')}';
}
