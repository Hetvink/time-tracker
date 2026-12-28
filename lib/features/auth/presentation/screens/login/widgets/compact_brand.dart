import 'package:flutter/material.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';

/// Clock and name above the form on narrow screens.
class CompactBrand extends StatelessWidget {
  const CompactBrand({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const StationClock(size: 104),
      const SizedBox(height: 14),
      Text('Time Trak', style: context.text.displayMedium),
    ],
  );
}
