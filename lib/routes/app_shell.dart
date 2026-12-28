import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/widgets/ui_kit.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/company/presentation/providers/company_provider.dart';
import '../features/focus/focus_panel.dart';
import '../features/focus/focus_timer.dart';
import 'command_palette.dart';

class ShellDestination {
  final int index;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String section;

  /// Shown in the phone bottom bar (others go under "More").
  final bool primary;
  final int badge;

  const ShellDestination({
    required this.index,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.section = 'Workspace',
    this.primary = true,
    this.badge = 0,
  });
}

/// Extra navigation entry that is not a page (e.g. "Open web portal").
class ShellLink {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const ShellLink(this.icon, this.label, this.onTap);
}

/// Colours of the header board. It stays dark in both themes, like the
/// indicator boards over a platform.
abstract final class _Board {
  static const background = Color(0xFF161A18);
  static const raised = Color(0xFF2A302D);
  static const text = Color(0xFFF3F4EF);
  static const muted = Color(0xFFB0B8B2);
}

/// Responsive app chrome:
/// * desktop — a header board with labelled destinations
/// * tablet  — the same board with icons only
/// * phone   — a slim board and a bottom bar with a "More" sheet
///
/// ⌘K / Ctrl+K opens the command palette everywhere; Alt+1…9 switches pages.
class AppShell extends StatefulWidget {
  final List<ShellDestination> destinations;
  final List<ShellLink> links;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget child;

  const AppShell({
    super.key,
    required this.destinations,
    this.links = const [],
    required this.selectedIndex,
    required this.onSelect,
    required this.child,
  });

  void openPalette(BuildContext context) => showCommandPalette(
    context,
    destinations: destinations,
    links: links,
    onSelect: onSelect,
  );

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Physical keys: Option+digit types a symbol on a Mac.
  static const _digits = [
    PhysicalKeyboardKey.digit1,
    PhysicalKeyboardKey.digit2,
    PhysicalKeyboardKey.digit3,
    PhysicalKeyboardKey.digit4,
    PhysicalKeyboardKey.digit5,
    PhysicalKeyboardKey.digit6,
    PhysicalKeyboardKey.digit7,
    PhysicalKeyboardKey.digit8,
    PhysicalKeyboardKey.digit9,
  ];

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// Listens to the keyboard directly, so shortcuts also work when nothing on
  /// the page has focus. Dialogs and pushed pages keep their own keys.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final keys = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.keyK &&
        (keys.isMetaPressed || keys.isControlPressed)) {
      widget.openPalette(context);
      return true;
    }
    final digit = _digits.indexOf(event.physicalKey);
    final typing =
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorStateOfType<EditableTextState>() !=
        null;
    if (keys.isAltPressed &&
        !typing &&
        digit >= 0 &&
        digit < widget.destinations.length) {
      widget.onSelect(widget.destinations[digit].index);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final content = _PageSwitcher(
      pageKey: widget.selectedIndex,
      child: widget.child,
    );
    if (context.isPhone) return _PhoneShell(shell: widget, content: content);
    return Scaffold(
      body: Column(
        children: [
          _HeaderBoard(shell: widget),
          Expanded(child: content),
        ],
      ),
    );
  }
}

/// Quick cross-fade between pages.
class _PageSwitcher extends StatelessWidget {
  final Object pageKey;
  final Widget child;
  const _PageSwitcher({required this.pageKey, required this.child});

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: KeyedSubtree(key: ValueKey(pageKey), child: child),
    );
  }
}

// -----------------------------------------------------------------------------
// Header board (tablet and up)
// -----------------------------------------------------------------------------

class _HeaderBoard extends StatelessWidget {
  final AppShell shell;
  const _HeaderBoard({required this.shell});

  @override
  Widget build(BuildContext context) {
    final width = context.screenWidth;
    final labelled = width >= 1080;
    final company = context.watch<CompanyProvider>();
    return Material(
      color: _Board.background,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.gutter - 8),
            child: Row(
              children: [
                const SizedBox(width: 8),
                const BrandMark(size: 34, tile: false),
                if (width >= 1280) ...[
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 170),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Time Trak',
                          style: context.text.titleMedium?.copyWith(
                            color: _Board.text,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          company.company?.name ??
                              (company.isSuperAdmin
                                  ? 'Platform console'
                                  : 'Workspace'),
                          style: context.text.bodySmall?.copyWith(
                            color: _Board.muted,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(width: labelled ? 24 : 12),
                Expanded(
                  child: _BoardNav(shell: shell, labelled: labelled),
                ),
                const SizedBox(width: 8),
                _BoardButton(
                  tooltip: 'Search and commands (⌘K or Ctrl+K)',
                  icon: Icons.search_rounded,
                  label: width >= 1360 ? 'Search' : null,
                  onTap: () => shell.openPalette(context),
                ),
                const SizedBox(width: 6),
                const _FocusChip(),
                const SizedBox(width: 6),
                const _AccountMenu(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Destinations with one marker that slides under the current page.
class _BoardNav extends StatefulWidget {
  final AppShell shell;
  final bool labelled;
  const _BoardNav({required this.shell, required this.labelled});

  @override
  State<_BoardNav> createState() => _BoardNavState();
}

class _BoardNavState extends State<_BoardNav> {
  final _keys = <int, GlobalKey>{};
  final _row = GlobalKey();
  Rect? _marker;

  void _measure() {
    if (!mounted) return;
    final item = _keys[widget.shell.selectedIndex]?.currentContext
        ?.findRenderObject();
    final row = _row.currentContext?.findRenderObject();
    if (item is! RenderBox || row is! RenderBox || !item.hasSize) return;
    final next = item.localToGlobal(Offset.zero, ancestor: row) & item.size;
    if (next != _marker) setState(() => _marker = next);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final shell = widget.shell;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Stack(
        key: _row,
        children: [
          SizedBox(
            height: 64,
            child: Row(
              children: [
                for (final d in shell.destinations)
                  _BoardNavItem(
                    key: _keys.putIfAbsent(d.index, GlobalKey.new),
                    icon: d.icon,
                    label: d.label,
                    badge: d.badge,
                    selected: d.index == shell.selectedIndex,
                    labelled: widget.labelled,
                    onTap: () => shell.onSelect(d.index),
                  ),
                for (final l in shell.links)
                  _BoardNavItem(
                    icon: l.icon,
                    label: l.label,
                    labelled: widget.labelled,
                    onTap: l.onTap,
                  ),
              ],
            ),
          ),
          if (_marker != null)
            AnimatedPositioned(
              duration: reduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeInOutCubic,
              left: _marker!.left + 10,
              width: _marker!.width - 20,
              bottom: 0,
              height: 4,
              child: const ColoredBox(color: AppColors.now),
            ),
        ],
      ),
    );
  }
}

class _BoardNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final bool selected;
  final bool labelled;
  final VoidCallback onTap;

  const _BoardNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.labelled,
    required this.onTap,
    this.badge = 0,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? _Board.text : _Board.muted;
    final item = Semantics(
      selected: selected,
      button: true,
      label: badge > 0 ? '$label, $badge pending' : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        hoverColor: _Board.raised,
        focusColor: _Board.raised,
        child: Container(
          height: 64,
          padding: EdgeInsets.symmetric(horizontal: labelled ? 12 : 14),
          child: Row(
            children: [
              if (labelled)
                Text(
                  label,
                  style: context.text.labelLarge?.copyWith(color: color),
                )
              else
                AppIcon(icon, size: 21, color: color),
              if (badge > 0) ...[const SizedBox(width: 6), _CountBadge(badge)],
            ],
          ),
        ),
      ),
    );
    return labelled ? item : Tooltip(message: label, child: item);
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  const _CountBadge(this.count);

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 18),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: AppColors.warning,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Text(
      '$count',
      textAlign: TextAlign.center,
      style: context.text.labelSmall
          ?.weight(FontWeight.w600)
          .copyWith(color: _Board.background),
    ),
  );
}

class _BoardButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final String? label;
  final Color? fill;
  final VoidCallback onTap;

  const _BoardButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.label,
    this.fill,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: fill ?? _Board.raised,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 40,
          constraints: const BoxConstraints(minWidth: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(icon, size: 19, color: _Board.text),
              if (label != null) ...[
                const SizedBox(width: 8),
                Text(
                  label!,
                  style: context.text.labelLarge?.copyWith(
                    color: _Board.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Opens the focus timer and shows its countdown while it runs.
class _FocusChip extends StatelessWidget {
  const _FocusChip();

  @override
  Widget build(BuildContext context) {
    final t = context.watch<FocusTimer>();
    return _BoardButton(
      tooltip: 'Focus timer',
      icon: Icons.timer_rounded,
      label: t.isIdle ? null : formatCountdown(t.left),
      fill: switch (t.phase) {
        FocusPhase.idle => null,
        FocusPhase.focus => AppColors.primary,
        FocusPhase.rest => const Color(0xFF94610F),
      },
      onTap: () => showFocusTimer(context),
    );
  }
}

/// Avatar with account details, theme choice, version and sign-out.
class _AccountMenu extends StatelessWidget {
  const _AccountMenu();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = context.watch<CompanyProvider>().context?.user;
    final theme = context.watch<ThemeController>();
    final name =
        user?.displayName ?? auth.user?.email?.split('@').first ?? 'You';
    return PopupMenuButton<String>(
      tooltip: AppStrings.account,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      onSelected: (v) async {
        if (v != 'signout') return theme.setMode(ThemeMode.values.byName(v));
        if (await confirmAction(
          context,
          title: AppStrings.signOut2,
          message: 'You can sign back in at any time.',
          confirmLabel: 'Sign out',
        )) {
          auth.signOut();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.text,
                ),
              ),
              Text(auth.user?.email ?? '', style: context.text.bodySmall),
            ],
          ),
        ),
        const PopupMenuDivider(),
        for (final (mode, icon, label) in [
          (ThemeMode.light, Icons.light_mode_rounded, 'Light theme'),
          (ThemeMode.dark, Icons.dark_mode_rounded, 'Dark theme'),
          (ThemeMode.system, Icons.brightness_auto_rounded, 'Match system'),
        ])
          PopupMenuItem(
            value: mode.name,
            child: Row(
              children: [
                AppIcon(icon, size: 18),
                const SizedBox(width: 12),
                Expanded(child: Text(label)),
                if (theme.mode == mode)
                  const AppIcon(Icons.check_rounded, size: 18),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'signout',
          child: Row(
            children: [
              AppIcon(Icons.logout_rounded, size: 18, color: AppColors.danger),
              SizedBox(width: 12),
              Text(AppStrings.signOut),
            ],
          ),
        ),
        PopupMenuItem(
          enabled: false,
          height: 32,
          child: FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, s) => Text(
              s.hasData ? 'Version ${s.data!.version}' : '',
              style: context.text.bodySmall,
            ),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: UserAvatar(name: name, imageUrl: user?.avatarUrl, radius: 17),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Phone
// -----------------------------------------------------------------------------

class _PhoneShell extends StatelessWidget {
  final AppShell shell;
  final Widget content;

  const _PhoneShell({required this.shell, required this.content});

  @override
  Widget build(BuildContext context) {
    final primary = shell.destinations.where((d) => d.primary).take(4).toList();
    final more = shell.destinations.where((d) => !primary.contains(d)).toList();
    final hasMore = more.isNotEmpty || shell.links.isNotEmpty;
    final current = shell.destinations
        .where((d) => d.index == shell.selectedIndex)
        .firstOrNull;
    return Scaffold(
      body: Column(
        children: [
          Material(
            color: _Board.background,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    const BrandMark(size: 28, tile: false),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        current?.label ?? 'Time Trak',
                        style: context.text.titleMedium?.copyWith(
                          color: _Board.text,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _BoardButton(
                      tooltip: 'Search and commands',
                      icon: Icons.search_rounded,
                      onTap: () => shell.openPalette(context),
                    ),
                    const SizedBox(width: 6),
                    const _FocusChip(),
                    const SizedBox(width: 4),
                    const _AccountMenu(),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: content),
        ],
      ),
      bottomNavigationBar: ToolbarSurface(
        border: Border(top: BorderSide(color: context.colors.border)),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                for (final d in primary)
                  _BottomItem(
                    icon: d.icon,
                    label: d.label,
                    badge: d.badge,
                    selected: d.index == shell.selectedIndex,
                    onTap: () => shell.onSelect(d.index),
                  ),
                if (hasMore)
                  _BottomItem(
                    icon: Icons.more_horiz_rounded,
                    label: AppStrings.more,
                    badge: more.fold(0, (a, d) => a + d.badge),
                    selected: more.any((d) => d.index == shell.selectedIndex),
                    onTap: () => _showMore(context, more),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMore(BuildContext context, List<ShellDestination> more) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final d in more)
                ListTile(
                  leading: AppIcon(d.icon, size: 22),
                  title: Text(d.label),
                  trailing: d.badge > 0
                      ? _CountBadge(d.badge)
                      : const AppIcon(Icons.chevron_right_rounded, size: 18),
                  selected: d.index == shell.selectedIndex,
                  onTap: () {
                    Navigator.pop(ctx);
                    shell.onSelect(d.index);
                  },
                ),
              for (final l in shell.links)
                ListTile(
                  leading: AppIcon(l.icon, size: 22),
                  title: Text(l.label),
                  trailing: const AppIcon(Icons.open_in_new_rounded, size: 18),
                  onTap: () {
                    Navigator.pop(ctx);
                    l.onTap();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  const _BottomItem({
    required this.icon,
    required this.label,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.text : colors.textMuted;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              AnimatedContainer(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: 3,
                width: selected ? 34 : 0,
                color: AppColors.now,
              ),
              const Spacer(),
              Badge(
                isLabelVisible: badge > 0,
                offset: const Offset(12, -5),
                label: Text('$badge'),
                backgroundColor: AppColors.warning,
                textColor: _Board.background,
                child: AppIcon(icon, size: 22, color: color),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(color: color),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
