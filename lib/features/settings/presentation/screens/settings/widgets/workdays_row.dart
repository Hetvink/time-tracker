import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';
import 'package:time_trak/features/workspace/workspace_prefs.dart';

/// Which weekdays count towards the weekly target and the streak.
class WorkdaysRow extends StatelessWidget {
  const WorkdaysRow({super.key});

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final workspace = context.watch<WorkspacePrefs>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Working days',
            style: context.text.bodyLarge?.weight(FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, name) in _names.indexed)
                FilterChip(
                  label: Text(name),
                  selected: workspace.workdays.contains(i + 1),
                  onSelected: (_) => workspace.toggleWorkday(i + 1),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Days off do not break your streak or raise the weekly target.',
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
