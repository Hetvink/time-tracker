import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The app's own icon set: 24-unit line drawings with squared joints, in the
/// manner of station signage. Drop-in replacement for [Icon].
///
/// Call sites keep naming icons with [Icons] constants, which gives them
/// autocomplete and const-ness; [_aliases] says which drawing each one shows.
/// Anything without a drawing falls back to the Material glyph.
class AppIcon extends StatelessWidget {
  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Whether [icon] has its own drawing (used by tests).
  static bool hasDrawing(IconData icon) => _byIcon.containsKey(icon);

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final dimension = size ?? theme.size ?? 20;
    final tint = color ?? theme.color ?? const Color(0xFF000000);
    final body = _byIcon[icon];
    if (body == null) {
      return Icon(
        icon,
        size: dimension,
        color: tint,
        semanticLabel: semanticLabel,
      );
    }
    return SizedBox.square(
      dimension: dimension,
      // Centred like [Icon], so a parent that forces a larger box (a text
      // field's prefix) does not stretch the drawing.
      child: Center(
        child: SvgPicture.string(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="#000" stroke-width="1.7" '
          'stroke-linecap="square" stroke-linejoin="miter">$body</svg>',
          width: dimension,
          height: dimension,
          colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
          semanticsLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
        ),
      ),
    );
  }
}

final Map<IconData, String> _byIcon = {
  for (final e in _aliases.entries)
    for (final icon in e.value) icon: _drawings[e.key]!,
};

const _solid = 'fill="#000" stroke="none"';

const _drawings = <String, String>{
  'clock': '<circle cx="12" cy="12" r="8.6"/><path d="M12 7v5l3.4 2"/>',
  'stopwatch':
      '<circle cx="12" cy="13.4" r="7.4"/><path d="M12 9.6v3.8M9.6 2.9h4.8M18.2 6.4l1 1"/>',
  'hourglass':
      '<path d="M6.5 3.5h11M6.5 20.5h11M8 3.5c0 5 8 6 8 8.5s-8 3.500-8 8.500M16 3.500c0 5-8 6-8 8.500s8 3.500 8 8.500"/>',
  'home': '<path d="M4 11l8-7 8 7v9h-5.500v-5.500h-5V20H4z"/>',
  'dial':
      '<circle cx="12" cy="12" r="8.6"/><path d="M12 3.400v2.400M12 18.200v2.400M3.400 12h2.400M18.200 12h2.400M12 12l3-4"/>',
  'refresh':
      '<path d="M19.500 12a7.500 7.500 0 1 1-2.300-5.400M19.500 3.800v4h-4"/>',
  'coffee':
      '<path d="M4.500 9.500h12v6a4 4 0 0 1-4 4h-4a4 4 0 0 1-4-4zM16.500 11h1.300a2.300 2.300 0 0 1 0 4.600h-1.300M8.500 3.800v2.400M12.500 3.800v2.400"/>',
  'calendar':
      '<path d="M4 5.500h16v15H4zM4 10h16M8.500 3.200v3.600M15.500 3.200v3.600"/>',
  'day':
      '<path d="M4 5.500h16v15H4zM4 10h16M8.500 3.200v3.600M15.500 3.200v3.600"/><path $_solid d="M10 13h4v4h-4z"/>',
  'calendarOff':
      '<path d="M4 5.500h16v15H4zM4 10h16M8.500 3.200v3.600M15.500 3.200v3.600M9.500 13l5 5M14.500 13l-5 5"/>',
  'out':
      '<path d="M10 4H4.500v16H10M9.500 12H20M16 7.800l4.200 4.200-4.200 4.200"/>',
  'in':
      '<path d="M14 4h5.500v16H14M4 12h10.500M10.500 7.800l4.200 4.200-4.200 4.200"/>',
  'grid':
      '<path d="M4 4h6.500v6.500H4zM13.500 4H20v6.500h-6.500zM4 13.500h6.500V20H4zM13.500 13.500H20V20h-6.500z"/>',
  'download':
      '<path d="M12 3.500v11M7.600 10.600l4.400 4.400 4.400-4.400M4 20h16"/>',
  'chart': '<path d="M3.500 17l5-6 4 3.500 7.500-9M15.500 5.500H20V10"/>',
  'bars': '<path d="M5 20v-7M12 20V4M19 20v-11"/>',
  'bolt': '<path d="M13 3L5 13.500h6L10 21l8.500-11H12z"/>',
  'shield':
      '<path d="M12 3.200l7.500 2.600v5.700c0 4.500-3.200 7.600-7.500 9.300-4.300-1.700-7.500-4.800-7.500-9.300V5.800z"/>',
  'shieldCheck':
      '<path d="M12 3.200l7.500 2.600v5.700c0 4.500-3.200 7.600-7.500 9.300-4.300-1.700-7.500-4.800-7.500-9.300V5.800zM8.600 11.800l2.500 2.500 4.400-4.600"/>',
  'check': '<path d="M4.500 12.500l5 5 10-11"/>',
  'checkCircle':
      '<circle cx="12" cy="12" r="8.6"/><path d="M8 12.300l2.800 2.800 5.200-5.600"/>',
  'person':
      '<circle cx="12" cy="8" r="4"/><path d="M4.500 20.500c.4-4.500 3.400-6.500 7.500-6.500s7.100 2 7.500 6.500"/>',
  'people':
      '<circle cx="9" cy="8.500" r="3.500"/><path d="M2.800 19.500c.3-4 2.800-5.700 6.200-5.700s5.900 1.700 6.200 5.700M15.500 5.300a3.400 3.400 0 0 1 0 6.400M17.300 14.200c2.300.6 3.700 2.200 3.900 5.300"/>',
  'personAdd':
      '<circle cx="9.500" cy="8" r="3.800"/><path d="M2.800 20c.3-4.200 3-6 6.700-6s6.400 1.800 6.700 6M18.500 6.500v6M15.500 9.500h6"/>',
  'personOff':
      '<circle cx="9.500" cy="8" r="3.800"/><path d="M2.800 20c.3-4.200 3-6 6.700-6s6.400 1.800 6.700 6M16.300 7.300l4.400 4.400M20.700 7.300l-4.400 4.400"/>',
  'personRemove':
      '<circle cx="9.500" cy="8" r="3.800"/><path d="M2.800 20c.3-4.200 3-6 6.700-6s6.400 1.800 6.700 6M15.500 9.500h6"/>',
  'personSearch':
      '<circle cx="9" cy="8" r="3.800"/><path d="M2.800 20c.3-4 2.600-5.900 5.900-6"/><circle cx="16" cy="16" r="3.300"/><path d="M18.500 18.500l2.300 2.300"/>',
  'left': '<path d="M14.500 5.500L8 12l6.500 6.500"/>',
  'right': '<path d="M9.500 5.500L16 12l-6.500 6.500"/>',
  'collapse':
      '<path d="M4 4.500h16v15H4zM9.500 4.500v15M16.500 9.500L14 12l2.500 2.500"/>',
  'expand':
      '<path d="M4 4.500h16v15H4zM9.500 4.500v15M13.500 9.500L16 12l-2.500 2.500"/>',
  'unfold': '<path d="M8 9.500L12 5.500l4 4M8 14.500l4 4 4-4"/>',
  'arrowRight': '<path d="M4 12h15.500M14 6.300l5.700 5.700-5.700 5.700"/>',
  'arrowLeft': '<path d="M20 12H4.500M10 6.300L4.300 12l5.700 5.700"/>',
  'at':
      '<circle cx="12" cy="12" r="3.700"/><path d="M15.700 8.500v5a2.400 2.400 0 0 0 4.800 0V12A8.500 8.500 0 1 0 17 18.900"/>',
  'alert':
      '<circle cx="12" cy="12" r="8.6"/><path d="M12 7.500v5.300M12 16v.2"/>',
  'warning': '<path d="M12 3.800L21 20H3zM12 10v4.500M12 17.200v.1"/>',
  'info':
      '<circle cx="12" cy="12" r="8.6"/><path d="M12 11.300v5M12 7.800v.1"/>',
  'help':
      '<circle cx="12" cy="12" r="8.6"/><path d="M9.500 9.700a2.500 2.500 0 1 1 3.600 2.200c-.8.400-1.100.9-1.100 1.800M12 16.500v.1"/>',
  'flag': '<path d="M5.500 21V4M5.500 4.500H19l-3 4.200 3 4.300H5.500"/>',
  'moon':
      '<path d="M19.500 14.200A8 8 0 0 1 9.800 4.500a8 8 0 1 0 9.700 9.700z"/>',
  'sun':
      '<circle cx="12" cy="12" r="3.800"/><path d="M12 3v1.800M12 19.200V21M3 12h1.800M19.200 12H21M5.600 5.600l1.300 1.300M17.100 17.100l1.300 1.300M18.400 5.600l-1.300 1.300M6.900 17.100l-1.300 1.300"/>',
  'auto':
      '<circle cx="12" cy="12" r="8.600"/><path $_solid d="M12 3.400a8.600 8.600 0 0 1 0 17.200z"/>',
  'sunset':
      '<path d="M3 18.500h18M6.500 15a5.500 5.500 0 0 1 11 0M12 4v3M4.800 8.800l1.500 1.500M19.200 8.800l-1.500 1.500"/>',
  'work': '<path d="M3.500 8h17v12h-17zM8.500 8V4.500h7V8M3.500 13h17"/>',
  'inbox':
      '<path d="M4 13.500l2.500-9h11l2.500 9V20H4zM4 13.500h5l1 2.500h4l1-2.500h5"/>',
  'globe':
      '<circle cx="12" cy="12" r="8.600"/><path d="M3.400 12h17.200M12 3.400c5 5 5 12.200 0 17.200M12 3.400c-5 5-5 12.200 0 17.200"/>',
  'layers':
      '<path d="M12 3.500l8.500 4.500-8.500 4.500L3.500 8zM3.500 12.200l8.500 4.500 8.500-4.500M3.500 16.200l8.500 4.500 8.500-4.500"/>',
  'note':
      '<path d="M5 3.500h14v17H5zM8.500 8.500h7M8.500 12h7M8.500 15.500h4"/>',
  'pause': '<path d="M8.500 5v14M15.500 5v14"/>',
  'play': '<path d="M7 4.500l12 7.500-12 7.500z"/>',
  'link':
      '<path d="M10 14l4-4M8.500 11.200l-2.700 2.700a3.300 3.300 0 0 0 4.600 4.600l2.500-2.500M15.500 12.800l2.700-2.700a3.300 3.300 0 0 0-4.600-4.600L11.100 8"/>',
  'block': '<circle cx="12" cy="12" r="8.600"/><path d="M6 6l12 12"/>',
  'building':
      '<path d="M4 20.500V4h9.500v16.500M13.500 9.500H20v11M2.500 20.500h19M7 8h3.500M7 12h3.500M7 16h3.500M16.500 13v.1M16.500 16.500v.1"/>',
  'dots':
      '<path $_solid d="M4 10.500h3v3H4zM10.500 10.500h3v3h-3zM17 10.500h3v3h-3z"/>',
  'dotsV':
      '<path $_solid d="M10.500 4h3v3h-3zM10.500 10.500h3v3h-3zM10.500 17h3v3h-3z"/>',
  'sliders':
      '<path d="M4 7h8.500M16.500 7H20M4 17h3.500M11.500 17H20"/><circle cx="14.500" cy="7" r="2"/><circle cx="9.500" cy="17" r="2"/>',
  'gauge':
      '<path d="M4.500 17.500a8.600 8.600 0 1 1 15 0M12 14l3.800-5.300"/><circle cx="12" cy="14" r="1.200"/>',
  'mail':
      '<path d="M3.500 5.500h17v13h-17zM3.500 6.500l8.500 6.500 8.500-6.500"/>',
  'donut':
      '<circle cx="12" cy="12" r="8.600"/><circle cx="12" cy="12" r="3.600"/><path d="M12 3.400v5M20 15l-4.700-1.700"/>',
  'live':
      '<circle cx="12" cy="12" r="1.800" $_solid/><path d="M8 16a5.700 5.700 0 0 1 0-8M16 8a5.700 5.700 0 0 1 0 8M5.200 18.800a9.600 9.600 0 0 1 0-13.600M18.800 5.200a9.600 9.600 0 0 1 0 13.600"/>',
  'search':
      '<circle cx="10.500" cy="10.500" r="6.300"/><path d="M15.300 15.300L20.500 20.500"/>',
  'searchOff':
      '<circle cx="10.500" cy="10.500" r="6.300"/><path d="M15.300 15.300L20.500 20.500M8.500 8.500l4 4M12.500 8.500l-4 4"/>',
  'streak':
      '<path d="M3 12h3.500M8.700 12h3.500M14.400 12h2.600M18 8l3.300 4-3.300 4"/><path d="M3 7.500v9"/>',
  'trophy':
      '<path d="M7.500 4h9v6a4.500 4.500 0 0 1-9 0zM7.500 5.500H4V8a3.500 3.500 0 0 0 3.700 3.500M16.500 5.500H20V8a3.500 3.500 0 0 1-3.700 3.500M12 14.500V18M8 20.500h8"/>',
  'target':
      '<circle cx="12" cy="12" r="8.600"/><circle cx="12" cy="12" r="4.300"/><path d="M12 12v.1"/>',
  'table':
      '<path d="M3.500 5h17v14h-17zM3.500 10h17M3.500 14.500h17M9.500 5v14"/>',
  'swap':
      '<path d="M4 8.500h15.500M16 5l3.700 3.500L16 12M20 15.500H4.500M8 12l-3.700 3.500L8 19"/>',
  'lock':
      '<path d="M5 10.500h14v10H5zM8 10.500V7.500a4 4 0 0 1 8 0v3M12 14.500v2.500"/>',
  'eye':
      '<path d="M2.500 12c5-8 14-8 19 0-5 8-14 8-19 0z"/><circle cx="12" cy="12" r="2.800"/>',
  'eyeOff':
      '<path d="M2.500 12c5-8 14-8 19 0-5 8-14 8-19 0z"/><circle cx="12" cy="12" r="2.800"/><path d="M4.500 19.500l15-15"/>',
  'key':
      '<circle cx="8" cy="15.500" r="4.200"/><path d="M11 12.500l8.500-8.500M16 7.500l3 3"/>',
  'external':
      '<path d="M13.500 4H20v6.500M20 4l-9 9M10 5.500H4V20h14.500v-6"/>',
  'ruler':
      '<path d="M2.500 8h19v8h-19zM6.500 8v3M10.200 8v4.500M13.900 8v3M17.500 8v4.500"/>',
  'timeline':
      '<path d="M3.500 6.500h9M8 12h12.500M5.500 17.500h8"/><path d="M3.500 4.500v4M20.500 10v4"/>',
  'receipt':
      '<path d="M5.500 3.500h13v17l-2.200-1.500-2.200 1.500-2.100-1.500-2.100 1.500-2.200-1.500-2.200 1.500zM9 8.500h6M9 12.500h6"/>',
  'pulse': '<path d="M2.800 12h4.500L10 5l4 14 2.700-7h4.500"/>',
  'shapes':
      '<circle cx="7.500" cy="16.500" r="3.700"/><path d="M12 3.500l4.200 7H7.800zM14 13.500h6.500V20H14z"/>',
  'window':
      '<path d="M3.500 4.500h17v15h-17zM3.500 9h17M6.700 6.800v.1M9.500 6.800v.1"/>',
  'palette':
      '<path d="M4 4h5.500v12.500a2.750 2.750 0 0 1-5.500 0zM9.500 8.500l4-4 3.900 3.900-7.900 8M12.500 14.500H20V20H7"/>',
  'badge':
      '<path d="M3.500 6h17v13h-17zM14 10.500h3.500M14 14h3.500"/><circle cx="8.700" cy="11" r="1.900"/><path d="M5.900 16c.3-1.700 1.300-2.400 2.800-2.400s2.500.7 2.800 2.400"/>',
  'trash':
      '<path d="M4 6.500h16M9 6.500V4h6v2.500M6 6.500l1 14h10l1-14M10 10.500v6M14 10.500v6"/>',
  'restart':
      '<path d="M4.500 12a7.500 7.500 0 1 0 2.300-5.400M4.500 3.800v4h4"/>',
  'desktop': '<path d="M3 4.500h18v11.500H3zM12 16v4M8 20h8"/>',
  'devices':
      '<path d="M2.800 5h14v10.500h-14zM6 19.500h6.500M15.500 9.500h5.700v10h-5.700z"/>',
  'up': '<path d="M5.500 18.500l13-13M9 5.500h9.500V15"/>',
  'down': '<path d="M5.500 5.500l13 13M18.500 9v9.500H9"/>',
  'sort': '<path d="M4 6.500h16M4 12h10.500M4 17.500h5"/>',
  'sum': '<path d="M18 7V4.500H6l6.500 7.500L6 19.500h12V17"/>',
  'plus': '<path d="M12 4.500v15M4.500 12h15"/>',
  'send': '<path d="M3.500 4.500L21 12 3.500 19.500 6.500 12zM6.500 12H21"/>',
  'copy': '<path d="M8.500 8.500H20V20H8.500zM15.500 8.500V4H4v11.500h4.500"/>',
  'close': '<path d="M5.500 5.500l13 13M18.500 5.500l-13 13"/>',
  'cloudOff':
      '<path d="M7 18.500h10a4 4 0 0 0 1-7.900 6 6 0 0 0-11.400-1.400A4.700 4.700 0 0 0 7 18.500M4 20.500L19.500 5"/>',
  'phone': '<path d="M7 2.800h10v18.400H7zM11 18h2"/>',
  'bell':
      '<path d="M6 17V10.500a6 6 0 0 1 12 0V17M4 17h16M10.500 20h3M12 4.500V3"/>',
  'pencil':
      '<path d="M4 20l1-4.500L16.500 4l3.500 3.500L8.500 19zM14 6.500l3.500 3.500"/>',
  'keyboard':
      '<path d="M2.800 6h18.400v12H2.800zM6.500 9.800v.1M10.200 9.800v.1M13.900 9.800v.1M17.500 9.800v.1M8 14.300h8"/>',
  'compare':
      '<path d="M12 3.500v17M4 8h4.500M4 12h4.500M4 16h4.500M15.500 8H20M15.500 12H20M15.500 16H20"/>',
};

const _aliases = <String, List<IconData>>{
  'clock': [
    Icons.access_time_rounded,
    Icons.schedule_rounded,
    Icons.history_rounded,
    Icons.pending,
    Icons.timelapse_rounded,
  ],
  'stopwatch': [Icons.timer_rounded, Icons.timer_outlined],
  'hourglass': [
    Icons.hourglass_empty_rounded,
    Icons.hourglass_bottom_rounded,
    Icons.hourglass_top_rounded,
    Icons.hourglass_disabled_rounded,
  ],
  'home': [Icons.home_rounded],
  'dial': [Icons.space_dashboard_outlined, Icons.space_dashboard_rounded],
  'refresh': [Icons.refresh_rounded],
  'coffee': [Icons.coffee_rounded],
  'calendar': [
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
    Icons.calendar_today_rounded,
    Icons.calendar_view_month_rounded,
    Icons.date_range_rounded,
    Icons.event_rounded,
    Icons.event_note_rounded,
  ],
  'day': [Icons.today_rounded],
  'calendarOff': [Icons.event_busy_rounded],
  'out': [Icons.logout_rounded],
  'in': [Icons.login_rounded],
  'grid': [
    Icons.apps_rounded,
    Icons.apps_outage_rounded,
    Icons.grid_view_rounded,
  ],
  'download': [Icons.download_rounded],
  'chart': [
    Icons.insights_outlined,
    Icons.insights_rounded,
    Icons.auto_graph_rounded,
    Icons.analytics_rounded,
  ],
  'bars': [
    Icons.bar_chart_rounded,
    Icons.leaderboard_rounded,
    Icons.view_week_rounded,
  ],
  'bolt': [Icons.bolt_rounded],
  'shield': [
    Icons.shield_rounded,
    Icons.admin_panel_settings_outlined,
    Icons.admin_panel_settings_rounded,
  ],
  'shieldCheck': [Icons.verified_user_rounded, Icons.verified_rounded],
  'check': [Icons.check_rounded],
  'checkCircle': [
    Icons.check_circle_rounded,
    Icons.check_circle_outline_rounded,
    Icons.task_alt_rounded,
  ],
  'person': [Icons.person_rounded, Icons.person_outline_rounded],
  'people': [
    Icons.groups_outlined,
    Icons.groups_rounded,
    Icons.groups_2_rounded,
    Icons.people_alt_rounded,
  ],
  'personAdd': [
    Icons.person_add_alt_1_rounded,
    Icons.person_add_rounded,
    Icons.group_add_rounded,
    Icons.how_to_reg_rounded,
  ],
  'personOff': [Icons.person_off_rounded],
  'personRemove': [Icons.person_remove_rounded],
  'personSearch': [Icons.person_search_rounded],
  'left': [Icons.chevron_left_rounded],
  'right': [Icons.chevron_right_rounded],
  'collapse': [Icons.keyboard_double_arrow_left_rounded],
  'expand': [Icons.keyboard_double_arrow_right_rounded],
  'unfold': [Icons.unfold_more_rounded],
  'arrowRight': [Icons.arrow_forward_rounded],
  'arrowLeft': [Icons.arrow_back_rounded],
  'at': [Icons.alternate_email_rounded],
  'alert': [Icons.error_outline_rounded, Icons.error_outline],
  'warning': [Icons.warning_amber_rounded, Icons.warning_rounded],
  'info': [Icons.info_rounded, Icons.info_outline_rounded],
  'help': [Icons.help_outline_rounded],
  'flag': [Icons.flag_rounded],
  'moon': [
    Icons.bedtime_rounded,
    Icons.nights_stay_rounded,
    Icons.dark_mode_rounded,
  ],
  'sun': [Icons.light_mode_rounded, Icons.wb_sunny_rounded],
  'auto': [Icons.brightness_auto_rounded],
  'sunset': [Icons.wb_twilight_rounded],
  'work': [Icons.work_outline_rounded, Icons.work_history_rounded],
  'inbox': [Icons.inbox_rounded],
  'globe': [Icons.public_rounded, Icons.language_rounded],
  'layers': [Icons.layers_rounded],
  'note': [Icons.sticky_note_2_rounded],
  'pause': [Icons.pause_circle_outline_rounded, Icons.pause_rounded],
  'play': [Icons.play_arrow_rounded, Icons.play_circle_outline_rounded],
  'link': [Icons.link_rounded],
  'block': [Icons.block_rounded, Icons.cancel_outlined],
  'building': [
    Icons.business_rounded,
    Icons.domain_rounded,
    Icons.domain_disabled_rounded,
    Icons.add_business_rounded,
  ],
  'dots': [Icons.more_horiz_rounded],
  'dotsV': [Icons.more_vert_rounded],
  'sliders': [
    Icons.settings_outlined,
    Icons.settings_rounded,
    Icons.tune_rounded,
  ],
  'gauge': [Icons.speed_rounded],
  'mail': [
    Icons.mail_rounded,
    Icons.mail_outline_rounded,
    Icons.mark_email_unread_rounded,
  ],
  'donut': [Icons.donut_large_rounded],
  'live': [Icons.sensors_rounded],
  'search': [Icons.search_rounded],
  'searchOff': [Icons.search_off_rounded],
  'streak': [Icons.local_fire_department_rounded],
  'trophy': [Icons.emoji_events_rounded],
  'target': [Icons.center_focus_strong_rounded],
  'table': [Icons.table_rows_rounded],
  'swap': [Icons.swap_horiz_rounded],
  'lock': [Icons.lock_rounded, Icons.lock_outline_rounded],
  'eye': [Icons.visibility_rounded],
  'eyeOff': [Icons.visibility_off_rounded],
  'key': [Icons.key_rounded, Icons.lock_reset_rounded],
  'external': [Icons.open_in_new_rounded],
  'ruler': [Icons.straighten_rounded],
  'timeline': [Icons.view_timeline_rounded],
  'receipt': [Icons.receipt_long_rounded],
  'pulse': [Icons.psychology_rounded],
  'shapes': [Icons.category_rounded],
  'window': [Icons.window_rounded, Icons.web_asset_rounded],
  'palette': [Icons.palette_rounded],
  'badge': [Icons.badge_rounded],
  'trash': [Icons.delete_outline_rounded, Icons.delete_forever_rounded],
  'restart': [Icons.restart_alt_rounded],
  'desktop': [Icons.desktop_mac_rounded, Icons.desktop_windows_rounded],
  'devices': [Icons.devices_rounded],
  'up': [Icons.trending_up_rounded],
  'down': [Icons.trending_down_rounded],
  'sort': [Icons.sort_rounded],
  'sum': [Icons.functions_rounded],
  'plus': [Icons.add_rounded, Icons.fiber_new_rounded],
  'send': [
    Icons.send_rounded,
    Icons.schedule_send_rounded,
    Icons.rocket_launch_rounded,
  ],
  'copy': [Icons.copy_rounded],
  'close': [Icons.close_rounded],
  'cloudOff': [Icons.cloud_off_rounded],
  'phone': [Icons.phone_rounded],
  'bell': [Icons.notifications_active_rounded],
  'pencil': [Icons.edit_rounded],
  'keyboard': [Icons.keyboard_rounded],
  'compare': [Icons.compare_arrows_rounded],
};
