import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_trak/core/constants/app_strings.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';
import 'package:time_trak/features/insights/data/insights.dart';
import 'package:time_trak/features/insights/presentation/day_spans.dart';
import 'package:time_trak/features/workspace/workspace_prefs.dart';
import 'package:time_trak/routes/navigation_provider.dart';

/// This week as a timetable; a row opens that day.
class WeekCard extends StatelessWidget {
  final Insights insights;
  final Duration goal;
  const WeekCard({super.key, required this.insights, required this.goal});

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final workspace = context.watch<WorkspacePrefs>();
    final days = [
      for (var d = 0; d < 7; d++)
        DateTime(today.year, today.month, today.day - today.weekday + 1 + d),
    ];
    final total = days.fold(
      Duration.zero,
      (a, d) => a + (insights.daily[d] ?? Duration.zero),
    );
    final target = goal * workspace.workdays.length;
    return AppCard(
      title: AppStrings.thisWeek,
      subtitle: '${formatHm(total)} of ${formatHm(target)}',
      icon: Icons.view_timeline_rounded,
      child: WeekTimetable(
        insights: insights,
        days: days,
        goal: goal,
        isWorkday: workspace.isWorkday,
        onDayTap: context.read<NavigationProvider>().openDay,
      ),
    );
  }
}
