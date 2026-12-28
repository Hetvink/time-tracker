import 'package:flutter/material.dart';

import '../../../core/widgets/ui_kit.dart';
import '../data/insights.dart';

/// Work, breaks and sleep of one day as coloured spans for dials and ribbons.
List<DaySpan> daySpans(Insights insights, DateTime day) {
  final start = DateUtils.dateOnly(day);
  final end = DateTime(start.year, start.month, start.day + 1);
  bool inDay(DateTime a, DateTime b) => b.isAfter(start) && a.isBefore(end);
  return [
    for (final s in insights.sessions) ...[
      for (final w in s.workIntervals)
        if (inDay(w.start, w.end))
          DaySpan(w.start, w.end, AppColors.primary, label: 'Working'),
      for (final b in s.breaks)
        if (inDay(b.start, b.end))
          DaySpan(b.start, b.end, AppColors.warning, label: 'Break'),
    ],
  ];
}

/// Whole hours that cover every span on [days], at least [minHours] wide.
(int, int) hourWindow(
  Iterable<(DateTime, List<DaySpan>)> days, {
  int minHours = 10,
}) {
  var from = 24, to = 0;
  for (final (day, spans) in days) {
    final start = DateUtils.dateOnly(day);
    for (final s in spans) {
      final a = s.start.difference(start).inMinutes / 60;
      final b = s.end.difference(start).inMinutes / 60;
      if (a.floor() < from) from = a.floor();
      if (b.ceil() > to) to = b.ceil();
    }
  }
  if (from > to) return (8, 18); // nothing tracked
  from = (from - 1).clamp(0, 24);
  to = (to + 1).clamp(0, 24);
  while (to - from < minHours) {
    if (to < 24) to++;
    if (to - from < minHours && from > 0) from--;
  }
  return (from, to);
}

/// Several days as rows of a timetable sharing one hour axis.
class WeekTimetable extends StatelessWidget {
  final Insights insights;
  final List<DateTime> days;
  final Duration goal;
  final bool Function(DateTime day) isWorkday;
  final ValueChanged<DateTime>? onDayTap;

  const WeekTimetable({
    super.key,
    required this.insights,
    required this.days,
    required this.goal,
    required this.isWorkday,
    this.onDayTap,
  });

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final today = DateUtils.dateOnly(DateTime.now());
    final rows = [for (final d in days) (d, daySpans(insights, d))];
    final (from, to) = hourWindow(rows);
    final phone = context.isPhone;
    final lead = phone ? 54.0 : 72.0;
    final trail = phone ? 62.0 : 78.0;

    return Column(
      children: [
        for (final (d, spans) in rows)
          InkWell(
            onTap: onDayTap == null || d.isAfter(today)
                ? null
                : () => onDayTap!(d),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: lead,
                    child: Text(
                      '${_names[d.weekday - 1]} ${d.day}',
                      style: context.text.bodyMedium?.copyWith(
                        fontWeight: d == today
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: d.isAfter(today) || !isWorkday(d)
                            ? colors.textSubtle
                            : colors.text,
                      ),
                    ),
                  ),
                  Expanded(
                    child: DayRibbon(
                      day: d,
                      spans: spans,
                      fromHour: from,
                      toHour: to,
                      height: phone ? 18 : 22,
                    ),
                  ),
                  SizedBox(
                    width: trail,
                    child: _Total(
                      worked: insights.daily[d] ?? Duration.zero,
                      goal: isWorkday(d) ? goal : null,
                      future: d.isAfter(today),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(left: lead, right: trail, top: 2),
          child: RibbonAxis(fromHour: from, toHour: to),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  final Duration worked;
  final Duration? goal;
  final bool future;
  const _Total({
    required this.worked,
    required this.goal,
    required this.future,
  });

  @override
  Widget build(BuildContext context) {
    final met = goal != null && goal! > Duration.zero && worked >= goal!;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (met) ...[
            const AppIcon(
              Icons.check_rounded,
              size: 14,
              color: AppColors.primary,
              semanticLabel: 'Goal met',
            ),
            const SizedBox(width: 4),
          ],
          Text(
            future
                ? ''
                : worked == Duration.zero
                ? '–'
                : formatHm(worked),
            style: context.text.bodyMedium
                ?.weight(FontWeight.w600)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
