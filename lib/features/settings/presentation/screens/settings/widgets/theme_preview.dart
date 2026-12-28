import 'package:flutter/material.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';

class ThemePreview extends StatelessWidget {
  final ThemeMode mode;
  const ThemePreview({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    Widget pane(AppColors c) => Container(
      color: c.background,
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 11, color: const Color(0xFF161A18)),
          const SizedBox(height: 5),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final (lead, length) in [(1, 6), (2, 4), (1, 5)])
                    Row(
                      children: [
                        Spacer(flex: lead),
                        Expanded(
                          flex: length,
                          child: Container(height: 5, color: AppColors.primary),
                        ),
                        Spacer(flex: 9 - lead - length),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox(
        height: 78,
        child: switch (mode) {
          ThemeMode.light => pane(AppColors.light),
          ThemeMode.dark => pane(AppColors.dark),
          ThemeMode.system => Row(
            children: [
              Expanded(child: pane(AppColors.light)),
              Expanded(child: pane(AppColors.dark)),
            ],
          ),
        },
      ),
    );
  }
}
