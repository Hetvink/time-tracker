import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/widgets/ui_kit.dart';
import '../features/admin/presentation/screens/member_profile_page.dart';
import '../features/company/data/models/team_member.dart';
import '../features/company/data/repository/company_repository.dart';
import '../features/company/presentation/providers/company_provider.dart';
import '../features/focus/focus_panel.dart';
import '../features/focus/focus_timer.dart';
import 'app_shell.dart';
import 'navigation_provider.dart';

/// Search over pages, days, team members and actions.
Future<void> showCommandPalette(
  BuildContext context, {
  required List<ShellDestination> destinations,
  required List<ShellLink> links,
  required ValueChanged<int> onSelect,
}) {
  final host = Navigator.of(context).context;
  final focus = context.read<FocusTimer>();
  final theme = context.read<ThemeController>();
  final nav = context.read<NavigationProvider>();
  final company = context.read<CompanyProvider>();
  final repo = company.isCompanyAdmin
      ? context.read<CompanyRepository>()
      : null;
  final dark = context.isDark;

  return showDialog<void>(
    context: context,
    builder: (_) => _Palette(
      loadMembers: repo == null
          ? null
          : () => repo.getTeamMembers(companyId: company.company?.id),
      onOpenMember: (m) => MemberProfilePage.open(host, m),
      onOpenDay: destinations.any((d) => d.index == NavIndex.activity)
          ? nav.openDay
          : null,
      commands: [
        for (final (i, d) in destinations.indexed)
          _Command(
            d.icon,
            d.label,
            () => onSelect(d.index),
            hint: i < 9 ? 'Alt ${i + 1}' : null,
          ),
        for (final l in links) _Command(l.icon, l.label, l.onTap),
        if (focus.isIdle)
          _Command(
            Icons.timer_rounded,
            'Start a ${focus.focusMinutes}-minute focus round',
            focus.start,
          )
        else ...[
          _Command(
            focus.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            focus.isPaused ? 'Resume focus timer' : 'Pause focus timer',
            focus.isPaused ? focus.resume : focus.pause,
          ),
          _Command(Icons.close_rounded, 'Stop focus timer', focus.stop),
        ],
        _Command(
          Icons.tune_rounded,
          'Focus timer options',
          () => showFocusTimer(host),
        ),
        _Command(
          dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          dark ? 'Switch to light theme' : 'Switch to dark theme',
          () => theme.setMode(dark ? ThemeMode.light : ThemeMode.dark),
        ),
        _Command(
          Icons.psychology_rounded,
          theme.reducedMotion ? 'Turn motion on' : 'Reduce motion',
          () => theme.setReducedMotion(!theme.reducedMotion),
        ),
      ],
    ),
  );
}

class _Command {
  final IconData icon;
  final String label;
  final VoidCallback run;
  final String? hint;
  const _Command(this.icon, this.label, this.run, {this.hint});
}

/// Reads "yesterday", "12 dec", "12 dec 2025", "12/9" (day first) or an ISO
/// date. Dates without a year mean the most recent one; future days and
/// impossible dates give null.
DateTime? parseDay(String input, [DateTime? clock]) {
  final now = clock ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final q = input.trim().toLowerCase();
  if (q == 'today') return today;
  if (q == 'yesterday') return DateTime(now.year, now.month, now.day - 1);

  int? year, month, day;
  final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(q);
  final numeric = RegExp(
    r'^(\d{1,2})[/.](\d{1,2})(?:[/.](\d{4}))?$',
  ).firstMatch(q);
  final named = RegExp(
    r'^(\d{1,2})\s+([a-z]{3,9})(?:\s+(\d{4}))?$',
  ).firstMatch(q);
  if (iso != null) {
    year = int.parse(iso[1]!);
    month = int.parse(iso[2]!);
    day = int.parse(iso[3]!);
  } else if (numeric != null) {
    day = int.parse(numeric[1]!);
    month = int.parse(numeric[2]!);
    year = int.tryParse(numeric[3] ?? '');
  } else if (named != null) {
    const names = [
      'january', 'february', 'march', 'april', 'may', 'june', 'july', //
      'august', 'september', 'october', 'november', 'december',
    ];
    final i = names.indexWhere((n) => n.startsWith(named[2]!));
    if (i < 0) return null;
    day = int.parse(named[1]!);
    month = i + 1;
    year = int.tryParse(named[3] ?? '');
  }
  if (month == null || day == null) return null;
  var date = DateTime(year ?? now.year, month, day);
  if (year == null && date.isAfter(today)) {
    date = DateTime(now.year - 1, month, day);
  }
  // DateTime rolls 31 Feb over to March; reject instead.
  if (date.month != month || date.day != day || date.isAfter(today)) {
    return null;
  }
  return date;
}

class _Palette extends StatefulWidget {
  final List<_Command> commands;
  final Future<List<TeamMember>> Function()? loadMembers;
  final ValueChanged<TeamMember> onOpenMember;
  final ValueChanged<DateTime>? onOpenDay;

  const _Palette({
    required this.commands,
    required this.loadMembers,
    required this.onOpenMember,
    required this.onOpenDay,
  });

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  static const _rowHeight = 48.0;
  final _scroll = ScrollController();
  String _query = '';
  int _index = 0;
  List<TeamMember> _members = const [];

  @override
  void initState() {
    super.initState();
    widget.loadMembers?.call().then(
      (m) => mounted ? setState(() => _members = m) : null,
      onError: (Object e) => debugPrint('[Palette] team unavailable: $e'),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<_Command> get _results {
    final q = _query.trim().toLowerCase();
    final day = widget.onOpenDay == null ? null : parseDay(q);
    return [
      if (day != null)
        _Command(
          Icons.today_rounded,
          'Open ${DateFormat('EEEE, d MMMM y').format(day)}',
          () => widget.onOpenDay!(day),
        ),
      for (final c in widget.commands)
        if (q.isEmpty || c.label.toLowerCase().contains(q)) c,
      if (q.isNotEmpty)
        for (final m in _members)
          if (m.displayName.toLowerCase().contains(q) ||
              m.email.toLowerCase().contains(q))
            _Command(
              Icons.person_rounded,
              m.displayName,
              () => widget.onOpenMember(m),
              hint: memberStatus(m).$1,
            ),
    ];
  }

  void _move(int by) {
    final n = _results.length;
    if (n == 0) return;
    setState(() => _index = (_index + by) % n);
    final top = _index * _rowHeight;
    if (!_scroll.hasClients) return;
    final view = _scroll.position;
    if (top < view.pixels) {
      _scroll.jumpTo(top);
    } else if (top + _rowHeight > view.pixels + view.viewportDimension) {
      _scroll.jumpTo(top + _rowHeight - view.viewportDimension);
    }
  }

  void _run(_Command c) {
    Navigator.pop(context);
    c.run();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final colors = context.colors;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
      },
      child: Dialog(
        alignment: const Alignment(0, -0.6),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                onChanged: (v) => setState(() {
                  _query = v;
                  _index = 0;
                }),
                onSubmitted: (_) {
                  if (results.isNotEmpty) _run(results[_index]);
                },
                style: context.text.bodyLarge,
                decoration: InputDecoration(
                  hintText: widget.onOpenDay == null
                      ? 'Find a page or action'
                      : 'Find a page, person, or day (try “12 dec”)',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(14),
                    child: AppIcon(Icons.search_rounded, size: 20),
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
              Divider(height: 1, color: colors.border),
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    'Nothing matches “$_query”.',
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    controller: _scroll,
                    shrinkWrap: true,
                    itemExtent: _rowHeight,
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final c = results[i];
                      return InkWell(
                        onTap: () => _run(c),
                        child: Container(
                          color: i == _index ? colors.surfaceHover : null,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              AppIcon(c.icon, size: 19),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  c.label,
                                  style: context.text.bodyLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (c.hint != null)
                                Text(c.hint!, style: context.text.bodySmall),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
