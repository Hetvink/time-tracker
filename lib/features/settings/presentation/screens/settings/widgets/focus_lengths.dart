import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_trak/features/focus/focus_timer.dart';

import 'slider_row.dart';

/// Round and rest length of the focus timer.
class FocusLengths extends StatelessWidget {
  const FocusLengths({super.key});

  @override
  Widget build(BuildContext context) {
    // Not rebuilt by the countdown, only when a length changes.
    final (focus, rest) = context.select<FocusTimer, (int, int)>(
      (t) => (t.focusMinutes, t.restMinutes),
    );
    final timer = context.read<FocusTimer>();
    return Column(
      children: [
        SliderRow(
          title: 'Focus round',
          value: focus.toDouble(),
          min: 10,
          max: 90,
          divisions: 16,
          label: '$focus min',
          help: 'Applies from the next round.',
          onChanged: (v) => timer.setLengths(focus: v.round()),
        ),
        SliderRow(
          title: 'Rest',
          value: rest.toDouble(),
          min: 5,
          max: 30,
          divisions: 5,
          label: '$rest min',
          help: 'Starts by itself when a round is finished.',
          onChanged: (v) => timer.setLengths(rest: v.round()),
        ),
      ],
    );
  }
}
