import 'package:time_trak/features/insights/data/insights.dart'
    show prettySource;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';
import 'package:time_trak/features/insights/presentation/day_spans.dart';
import 'package:time_trak/features/timesheet/data/models/daily_timesheet.dart';

import 'date_badge.dart';
import 'goal_bar.dart';
import 'package:time_trak/core/constants/app_strings.dart';

class DaysTable extends StatelessWidget {
  final List<DailyTimeSheet> days;
  final Duration goal;
  const DaysTable({super.key, required this.days, required this.goal});

  static List<DaySpan> _spans(DailyTimeSheet d) => [
    for (final s in d.sessions)
      DaySpan(
        s.checkInTime,
        s.checkOutTime ?? DateTime.now(),
        AppColors.primary,
      ),
    // Drawn after the sessions, so they sit on top of them.
    for (final s in d.sessions)
      for (final b in s.breaks)
        DaySpan(b.startTime, b.endTime ?? DateTime.now(), AppColors.warning),
  ];

  /// First check-in to last check-out.
  static String _hours(DailyTimeSheet d) {
    if (d.sessions.isEmpty) return 'No sessions';
    final byStart = [...d.sessions]
      ..sort((a, b) => a.checkInTime.compareTo(b.checkInTime));
    final end = byStart.last.checkOutTime;
    return '${formatTime(byStart.first.checkInTime)} to '
        '${end == null ? 'now' : formatTime(end)}';
  }

  Widget _ribbon(DailyTimeSheet d, int from, int to) => Tooltip(
    message: _hours(d),
    child: DayRibbon(day: d.date, spans: _spans(d), fromHour: from, toHour: to),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = context.screenWidth < 760;
    final head = context.text.labelMedium?.copyWith(color: colors.textMuted);
    final num = context.text.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final today = DateUtils.dateOnly(DateTime.now());
    final (from, to) = hourWindow([for (final d in days) (d.date, _spans(d))]);

    return AppCard(
      title: AppStrings.dailyBreakdown,
      subtitle: AppStrings.tapADayToSeeItsSessions,
      icon: Icons.table_rows_rounded,
      bodyPadding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(
        children: [
          if (!compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(flex: 3, child: Text('Date', style: head)),
                  Expanded(
                    flex: 5,
                    child: RibbonAxis(fromHour: from, toHour: to),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Breaks',
                      style: head,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Worked',
                      style: head,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text('Progress', style: head),
                    ),
                  ),
                ],
              ),
            ),
          for (final d in days)
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: () => _showDay(context, d),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: DateUtils.isSameDay(d.date, today)
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : null,
                  border: Border(
                    top: BorderSide(
                      color: colors.border.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: compact
                    ? Row(
                        children: [
                          DateBadge(date: d.date),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatHm(d.totalWorkTime),
                                  style: num?.weight(FontWeight.w600),
                                ),
                                Text(
                                  '${_hours(d)} · ${formatHm(d.totalBreakTime)} breaks',
                                  style: context.text.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                _ribbon(d, from, to),
                              ],
                            ),
                          ),
                          AppIcon(
                            Icons.chevron_right_rounded,
                            color: colors.textSubtle,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                DateBadge(date: d.date),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    DateFormat('EEEE').format(d.date),
                                    style: context.text.bodyMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(flex: 5, child: _ribbon(d, from, to)),
                          Expanded(
                            flex: 2,
                            child: Text(
                              formatHm(d.totalBreakTime),
                              style: num,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              formatHm(d.totalWorkTime),
                              style: num?.weight(FontWeight.w600),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: GoalBar(
                                worked: d.totalWorkTime,
                                goal: goal,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDay(BuildContext context, DailyTimeSheet d) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              DateFormat('EEEE, d MMMM y').format(d.date),
              style: ctx.text.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${formatHm(d.totalWorkTime)} worked · ${formatHm(d.totalBreakTime)} breaks',
              style: ctx.text.bodyMedium?.copyWith(color: ctx.colors.textMuted),
            ),
            const SizedBox(height: 16),
            for (final (n, s) in d.sessions.indexed) ...[
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Session ${n + 1}', style: ctx.text.titleMedium),
                        const Spacer(),
                        StatusPill(
                          label: s.isClosed ? 'Closed' : 'Running',
                          color: s.isClosed
                              ? AppColors.primary
                              : AppColors.success,
                          dot: !s.isClosed,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InfoRow(
                      icon: Icons.login_rounded,
                      label: AppStrings.checkIn,
                      value:
                          '${formatTime(s.checkInTime)} · ${prettySource(s.checkInSource.name)}',
                    ),
                    InfoRow(
                      icon: Icons.logout_rounded,
                      label: AppStrings.checkOut,
                      value: s.checkOutTime == null
                          ? '—'
                          : '${formatTime(s.checkOutTime)} · ${prettySource(s.checkOutSource?.name)}',
                    ),
                    InfoRow(
                      icon: Icons.timer_rounded,
                      label: AppStrings.worked,
                      value: formatHm(s.workDuration),
                      valueColor: AppColors.primary,
                    ),
                    for (final b in s.breaks)
                      InfoRow(
                        icon: Icons.coffee_rounded,
                        label:
                            'Break ${formatTime(b.startTime)} – ${b.endTime == null ? 'now' : formatTime(b.endTime)}',
                        value: formatHm(b.duration),
                        valueColor: AppColors.warning,
                      ),
                    if (s.continuationReason != null)
                      InfoRow(
                        icon: Icons.link_rounded,
                        label: AppStrings.continued,
                        value: s.continuationReason!,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
