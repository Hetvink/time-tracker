import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/charts.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../workspace/workspace_prefs.dart';
import '../data/insights.dart';

/// Whose report is on screen: personal tools (notes, app ratings) only make
/// sense on one's own.
class InsightsScope {
  final bool isSelf;
  const InsightsScope({required this.isSelf});
}

/// Plain-text recap of a day, ready for a stand-up message.
String daySummary(Insights i, DateTime day, {String note = ''}) {
  final sessions = i.sessionsInRange;
  final lines = [DateFormat('EEEE, d MMMM y').format(day)];
  if (sessions.isEmpty) {
    lines.add('No time tracked.');
  } else {
    final open = sessions.first.isOpen;
    lines.add(
      'Worked ${formatHm(i.total)}, '
      '${formatTime(sessions.last.start)} to '
      '${open ? 'now' : formatTime(sessions.first.end)}, '
      'with ${formatHm(i.breakTotal)} of breaks.',
    );
    if (i.apps.isNotEmpty) {
      lines.add(
        'Mostly in ${i.apps.take(3).map((a) => '${a.name} (${formatHm(a.total)})').join(', ')}.',
      );
    }
  }
  if (note.isNotEmpty) lines.add('Note: $note');
  return lines.join('\n');
}

Future<void> copyDaySummary(
  BuildContext context,
  Insights i,
  DateTime day,
) async {
  final own = context.read<InsightsScope>().isSelf;
  final note = own ? context.read<WorkspacePrefs>().noteFor(day) : '';
  await Clipboard.setData(ClipboardData(text: daySummary(i, day, note: note)));
  if (context.mounted) showSnack(context, 'Summary copied');
}

/// A private note for one day, saved while typing.
class DayNoteCard extends StatefulWidget {
  final DateTime day;
  const DayNoteCard({super.key, required this.day});

  @override
  State<DayNoteCard> createState() => _DayNoteCardState();
}

class _DayNoteCardState extends State<DayNoteCard> {
  late final _text = TextEditingController(
    text: context.read<WorkspacePrefs>().noteFor(widget.day),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Day note',
    subtitle: 'Only on this device, only for you',
    icon: Icons.edit_rounded,
    child: TextField(
      controller: _text,
      minLines: 2,
      maxLines: 6,
      onChanged: (v) => context.read<WorkspacePrefs>().setNote(widget.day, v),
      decoration: const InputDecoration(
        hintText: 'What did you get done? Anything to pick up tomorrow?',
      ),
    ),
  );
}

/// How tracked app time splits between focus work, neutral and distraction,
/// using the ratings given in the list below it.
class AppBalanceCard extends StatelessWidget {
  final Insights insights;
  const AppBalanceCard({super.key, required this.insights});

  static Color colorOf(AppKind kind) => switch (kind) {
    AppKind.focus => AppColors.primary,
    AppKind.neutral => AppColors.idle,
    AppKind.distraction => AppColors.danger,
  };

  @override
  Widget build(BuildContext context) {
    if (!context.read<InsightsScope>().isSelf || insights.apps.isEmpty) {
      return const SizedBox.shrink();
    }
    final workspace = context.watch<WorkspacePrefs>();
    final totals = {for (final k in AppKind.values) k: Duration.zero};
    for (final a in insights.apps) {
      final k = workspace.kindOf(a.name);
      totals[k] = totals[k]! + a.total;
    }
    final all = insights.appTotal.inSeconds;
    return AppCard(
      title: 'Focus balance',
      subtitle: workspace.hasRatings
          ? '${all == 0 ? 0 : (totals[AppKind.focus]!.inSeconds / all * 100).round()}% of app time was focus work'
          : 'Open an app below and rate it to see your balance',
      icon: Icons.center_focus_strong_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 26,
            child: Row(
              children: [
                for (final k in AppKind.values)
                  if (totals[k]! > Duration.zero)
                    Expanded(
                      flex: totals[k]!.inSeconds,
                      child: Container(
                        margin: const EdgeInsets.only(right: 2),
                        color: colorOf(k),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (final k in AppKind.values)
                LegendDot(
                  color: colorOf(k),
                  label: '${k.label} ${formatHm(totals[k]!)}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
