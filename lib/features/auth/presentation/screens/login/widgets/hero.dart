import 'package:flutter/material.dart';

import 'package:time_trak/core/widgets/charts.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';

/// Left half of the sign-in screen: a running station clock and an example
/// of what a tracked day looks like.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    final big = context.screenWidth > 1240;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(72, 40, 48, 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StationClock(size: big ? 220 : 180),
              const SizedBox(height: 36),
              Text(
                'Your working day,\nkept on time.',
                style: context.text.displayLarge?.copyWith(
                  fontSize: big ? 56 : 46,
                  height: 1.04,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Time Trak records when you start, pause and finish on your '
                'computer, and turns it into a timesheet you can trust.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              const SizedBox(height: 32),
              const _SampleDay(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SampleDay extends StatelessWidget {
  const _SampleDay();

  @override
  Widget build(BuildContext context) {
    final day = DateTime(2000);
    DateTime at(int h, int m) => DateTime(2000, 1, 1, h, m);
    return Semantics(
      label: 'Example day: working from 8:40 to 17:20 with two breaks',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DayRibbon(
            day: day,
            fromHour: 7,
            toHour: 19,
            height: 26,
            spans: [
              DaySpan(at(8, 40), at(10, 30), AppColors.primary),
              DaySpan(at(10, 30), at(10, 45), AppColors.warning),
              DaySpan(at(10, 45), at(12, 30), AppColors.primary),
              DaySpan(at(12, 30), at(13, 15), AppColors.warning),
              DaySpan(at(13, 15), at(17, 20), AppColors.primary),
            ],
          ),
          const SizedBox(height: 6),
          const RibbonAxis(fromHour: 7, toHour: 19),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 18,
            children: [
              LegendDot(color: AppColors.primary, label: 'Working'),
              LegendDot(color: AppColors.warning, label: 'Break'),
            ],
          ),
        ],
      ),
    );
  }
}
