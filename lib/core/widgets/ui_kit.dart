import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../theme/app_theme.dart';
import 'app_icon.dart';
import 'motion.dart';
import 'responsive.dart';
import 'package:time_trak/core/constants/app_strings.dart';

export '../state/keep_alive.dart';
export '../state/submit_controller.dart';
export '../state/ticking.dart';
export 'app_icon.dart';
export 'brand_mark.dart';
export 'motion.dart';
export 'station_dial.dart';
export 'responsive.dart';
export '../../theme/app_theme.dart';

/// Shared building blocks for every screen, so pages follow the app theme
/// on every platform and width.

// =============================================================================
// Formatting
// =============================================================================

/// Width below which forms and dialogs switch to single-column layouts.
const double kCompactWidth = 720;

bool isCompact(BuildContext context) =>
    MediaQuery.sizeOf(context).width < kCompactWidth;

String formatHm(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h == 0) return '${m}m';
  return '${h}h ${m.toString().padLeft(2, '0')}m';
}

String formatSeconds(int seconds) => formatHm(Duration(seconds: seconds));

/// Hours with one decimal, e.g. "7.5h" — compact for charts.
String formatHoursShort(Duration d) {
  final h = d.inMinutes / 60;
  return h >= 10 ? '${h.round()}h' : '${h.toStringAsFixed(1)}h';
}

/// Live clock style "02:14:09".
String formatClock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}';
}

String formatTime(DateTime? t) =>
    t == null ? '—' : DateFormat('HH:mm').format(t.toLocal());

String formatRelative(DateTime? time) {
  if (time == null) return 'Never';
  final diff = DateTime.now().difference(time);
  if (diff.isNegative) {
    // Upcoming times ("in 2d"), e.g. when an invitation expires.
    final left = -diff;
    if (left.inMinutes < 60) return 'in ${left.inMinutes + 1}m';
    if (left.inHours < 48) return 'in ${left.inHours}h';
    return 'in ${left.inDays}d';
  }
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat('d MMM yyyy').format(time);
}

String formatDate(DateTime? time) =>
    time == null ? '—' : DateFormat('d MMM yyyy').format(time);

String greeting([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h < 5) return 'Working late';
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

// =============================================================================
// Feedback
// =============================================================================

void showSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            AppIcon(
              error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: error ? AppColors.danger : AppColors.success,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        width: isCompact(context) ? null : 480,
      ),
    );
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: AppIcon(
        destructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
        color: destructive ? AppColors.danger : AppColors.primary,
        size: 32,
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Text(message, textAlign: TextAlign.center),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

// =============================================================================
// Surfaces
// =============================================================================

/// Flat panel with a hairline border: the only card surface in the app.
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Material(
      // A tint is laid over the surface so translucent colours stay legible.
      color: color == null
          ? colors.surface
          : Color.alphaBlend(color!, colors.surface),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}

/// Solid bar behind toolbars and navigation.
class ToolbarSurface extends StatelessWidget {
  final Widget child;
  final Border? border;

  const ToolbarSurface({super.key, required this.child, this.border});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: context.colors.surface, border: border),
    child: child,
  );
}

/// Card with a title row, optional trailing actions and a body.
class AppCard extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget> actions;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? bodyPadding;

  const AppCard({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.actions = const [],
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.bodyPadding,
  });

  @override
  Widget build(BuildContext context) {
    final hasHeader = title != null || actions.isNotEmpty;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: SectionHeader(
                title: title ?? '',
                subtitle: subtitle,
                icon: icon,
                actions: actions,
              ),
            ),
          Padding(
            padding:
                bodyPadding ??
                (hasHeader
                    ? const EdgeInsets.fromLTRB(20, 14, 20, 20)
                    : padding),
            child: child,
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget> actions;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        if (icon != null) ...[
          AppIcon(icon, size: 19, color: colors.textMuted),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: context.text.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        ...actions,
      ],
    );
  }
}

// =============================================================================
// Page scaffolding
// =============================================================================

/// Page title row; actions wrap below the title on narrow screens.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? eyebrow;
  final List<Widget> actions;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!,
            style: context.text.labelMedium?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 2),
        ],
        Text(
          title,
          style: context.responsive(
            phone: context.text.headlineLarge,
            desktop: context.text.displayMedium,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: context.text.bodyMedium?.copyWith(color: colors.textMuted),
          ),
        ],
      ],
    );

    if (actions.isEmpty) return titleBlock;
    if (isCompact(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        ),
      ],
    );
  }
}

/// Standard scrolling page: header, then [children] in a max-width column
/// with responsive gutters and pull-to-refresh.
class AppPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? eyebrow;
  final List<Widget> actions;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double maxWidth;
  final double spacing;

  const AppPage({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.actions = const [],
    required this.children,
    this.onRefresh,
    this.maxWidth = 1360,
    this.spacing = 20,
  });

  @override
  Widget build(BuildContext context) {
    final gutter = context.gutter;
    final items = <Widget>[
      PageHeader(
        title: title,
        subtitle: subtitle,
        eyebrow: eyebrow,
        actions: actions,
      ),
      ...children,
    ];

    Widget list = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, gutter + 24),
      itemCount: items.length,
      separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 24 : spacing),
      itemBuilder: (context, i) {
        return ContentWidth(maxWidth: maxWidth, child: items[i]);
      },
    );
    if (onRefresh != null) {
      list = RefreshIndicator(onRefresh: onRefresh!, child: list);
    }
    return Scaffold(backgroundColor: Colors.transparent, body: list);
  }
}

/// Centered, width-limited scroll area used by form-like pages.
class CenteredScroll extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const CenteredScroll({super.key, required this.child, this.maxWidth = 640});

  @override
  Widget build(BuildContext context) {
    final pad = context.gutter;
    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

// =============================================================================
// Badges, avatars
// =============================================================================

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool dot;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.dot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Bounded so the label can ellipsize even inside an unbounded Row.
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? 0.22 : 0.13),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            AppIcon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                // Pulled toward the text colour so small labels stay readable.
                color: Color.lerp(color, context.colors.text, 0.45),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double radius;
  final Color? statusColor;

  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 18,
    this.statusColor,
  });

  static Color colorFor(String name) =>
      AppColors.chartAt(name.codeUnits.fold(0, (a, b) => a + b));

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    final tint = colorFor(name);

    final avatar = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(tint, Colors.black, 0.12),
        image: hasImage
            ? DecorationImage(
                image: NetworkImage(imageUrl!),
                fit: BoxFit.cover,
                onError: (_, _) {},
              )
            : null,
      ),
      alignment: Alignment.center,
      child: hasImage
          ? null
          : Text(
              initials.isEmpty ? '?' : initials,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.72,
              ),
            ),
    );
    if (statusColor == null) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: radius * 0.62,
            height: radius * 0.62,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

/// Icon on a tinted square, for list leads.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.md),
      color: color.withValues(alpha: context.isDark ? 0.22 : 0.13),
    ),
    child: AppIcon(
      icon,
      color: Color.lerp(
        color,
        context.colors.text,
        context.isDark ? 0.35 : 0.1,
      ),
      size: size * 0.52,
    ),
  );
}

// =============================================================================
// Stats
// =============================================================================

/// Headline number with icon, optional delta and sparkline. Tilts in 3D.
class KpiCard extends StatelessWidget {
  final String label;
  final String? value;
  final double? numeric;
  final String Function(double)? format;
  final IconData icon;
  final Color color;
  final String? caption;
  final double? delta; // fraction, e.g. 0.12 = +12 %
  final List<double>? spark;
  final VoidCallback? onTap;
  final bool loading;

  const KpiCard({
    super.key,
    required this.label,
    this.value,
    this.numeric,
    this.format,
    required this.icon,
    required this.color,
    this.caption,
    this.delta,
    this.spark,
    this.onTap,
    this.loading = false,
  }) : assert(value != null || (numeric != null && format != null));

  /// Convenience for durations.
  factory KpiCard.duration({
    Key? key,
    required String label,
    required Duration duration,
    required IconData icon,
    required Color color,
    String? caption,
    double? delta,
    List<double>? spark,
    VoidCallback? onTap,
    bool loading = false,
  }) => KpiCard(
    key: key,
    label: label,
    numeric: duration.inSeconds.toDouble(),
    format: (v) => formatSeconds(v.round()),
    icon: icon,
    color: color,
    caption: caption,
    delta: delta,
    spark: spark,
    onTap: onTap,
    loading: loading,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final phone = context.isPhone;
    return PressCard(
      onTap: onTap,
      child: SurfaceCard(
        padding: EdgeInsets.all(phone ? 14 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                AppIcon(icon, size: 18, color: color),
              ],
            ),
            const SizedBox(height: 10),
            if (loading)
              const Skeleton(width: 110, height: 36)
            else
              SizedBox(
                height: phone ? 34 : 40,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: numeric == null
                      ? Text(value!, style: _figure(phone), maxLines: 1)
                      : TweenAnimationBuilder<double>(
                          tween: Tween(end: numeric),
                          duration: reduceMotion(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => Text(
                            format!(v),
                            style: _figure(phone),
                            maxLines: 1,
                          ),
                        ),
                ),
              ),
            const SizedBox(height: 6),
            // Always reserve the caption line so cards in a row match.
            SizedBox(
              height: 24,
              child: Row(
                children: [
                  if (delta != null) ...[
                    _Delta(delta: delta!),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      caption ?? '',
                      style: context.text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (spark != null && spark!.length > 1 && !phone)
                    SizedBox(
                      width: 64,
                      height: 20,
                      child: CustomPaint(painter: _SparkPainter(spark!, color)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle _figure(bool phone) =>
      AppTheme.figures(size: phone ? 32 : 38);
}

/// Change against the previous period. Neutral ink with an arrow: more hours
/// is not automatically good, so it isn't coloured as if it were.
class _Delta extends StatelessWidget {
  final double delta;
  const _Delta({required this.delta});

  @override
  Widget build(BuildContext context) {
    final up = delta >= 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
          size: 13,
          color: context.colors.text,
        ),
        const SizedBox(width: 3),
        Text(
          '${(delta.abs() * 100).round()}%',
          style: context.text.labelMedium,
        ),
      ],
    );
  }
}

/// Small columns, one per value.
class _SparkPainter extends CustomPainter {
  final List<double> values;
  final Color color;
  _SparkPainter(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Long ranges keep the most recent values that still read as columns.
    final shown = values.length > 16
        ? values.sublist(values.length - 16)
        : values;
    final peak = shown.reduce(math.max);
    final slot = size.width / shown.length;
    for (final (i, v) in shown.indexed) {
      final h = peak <= 0 ? 0.0 : v / peak * size.height;
      canvas.drawRect(
        Rect.fromLTWH(
          i * slot,
          size.height - math.max(1.5, h),
          math.max(1.5, slot - 2),
          math.max(1.5, h),
        ),
        Paint()..color = color.withValues(alpha: v <= 0 ? 0.3 : 1),
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.color != color;
}

/// Kept for older call sites; a compact [KpiCard].
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) =>
      KpiCard(label: label, value: value, icon: icon, color: color);
}

/// Lays out [children] in a responsive grid of equal-width tiles.
class ResponsiveTiles extends StatelessWidget {
  final List<Widget> children;
  final double minTileWidth;

  const ResponsiveTiles({
    super.key,
    required this.children,
    this.minTileWidth = 200,
  });

  @override
  Widget build(BuildContext context) => AdaptiveGrid(
    minItemWidth: minTileWidth,
    phoneMinItemWidth: 150,
    spacing: 14,
    children: children,
  );
}

/// Circular progress with a centered label.
class ProgressRing extends StatelessWidget {
  final double progress; // 0..1 (may exceed 1)
  final double size;
  final double stroke;
  final Widget? center;
  final Color color;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 120,
    this.stroke = 12,
    this.center,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final track = context.colors.surfaceHover;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress.clamp(0, 1).toDouble()),
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => CustomPaint(
          painter: _RingPainter(v, stroke, track, color),
          child: Center(child: child),
        ),
        child: center,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final double stroke;
  final Color track;
  final Color color;
  _RingPainter(this.v, this.stroke, this.track, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (v <= 0) return;
    canvas.drawArc(
      r,
      -math.pi / 2,
      2 * math.pi * v,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v || old.track != track;
}

/// Label / value pair used in detail panels.
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          if (icon != null) ...[
            AppIcon(icon, size: 16, color: colors.textSubtle),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              label,
              style: context.text.bodyMedium?.copyWith(color: colors.textMuted),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: context.text.bodyMedium
                  ?.weight(FontWeight.w600)
                  .copyWith(
                    color: valueColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal bar showing a share of a total (app usage lists etc.).
class ShareBar extends StatelessWidget {
  final String label;
  final String trailing;
  final double fraction;
  final Color color;
  final String? sublabel;

  const ShareBar({
    super.key,
    required this.label,
    required this.trailing,
    required this.fraction,
    required this.color,
    this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: context.text.bodyMedium?.weight(FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                trailing,
                style: context.text.bodyMedium?.copyWith(
                  color: colors.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (sublabel != null)
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 2),
              child: Text(
                sublabel!,
                style: context.text.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(1),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: fraction.clamp(0, 1).toDouble()),
              duration: reduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                color: color,
                backgroundColor: colors.surfaceHover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Controls
// =============================================================================

/// Pill-style segmented control that scrolls horizontally on small screens.
class SegmentedTabs<T> extends StatelessWidget {
  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;
  final bool expand;

  const SegmentedTabs({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final buttons = [
      for (final (v, label) in items)
        _Segment(
          label: label,
          selected: v == value,
          onTap: () => onChanged(v),
          expand: expand,
        ),
    ];
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: buttons,
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: expand
          ? row
          : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool expand;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.expand,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.text : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.labelMedium?.copyWith(
          color: selected ? colors.surface : colors.textMuted,
        ),
      ),
    );
    final tappable = Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: child,
      ),
    );
    return expand ? Expanded(child: tappable) : tappable;
  }
}

/// "‹  September 2026  ›" style stepper with an optional picker on tap.
class PeriodStepper extends StatelessWidget {
  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onTapLabel;
  final VoidCallback? onToday;

  const PeriodStepper({
    super.key,
    required this.label,
    this.onPrevious,
    this.onNext,
    this.onTapLabel,
    this.onToday,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: AppStrings.previous,
            visualDensity: VisualDensity.compact,
            onPressed: onPrevious,
            icon: const AppIcon(Icons.chevron_left_rounded),
          ),
          Flexible(
            child: InkWell(
              onTap: onTapLabel,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onTapLabel != null) ...[
                      const AppIcon(
                        Icons.calendar_today_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: context.text.labelLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: AppStrings.next,
            visualDensity: VisualDensity.compact,
            onPressed: onNext,
            icon: const AppIcon(Icons.chevron_right_rounded),
          ),
          if (onToday != null) ...[
            Container(width: 1, height: 22, color: colors.border),
            if (context.isPhone)
              IconButton(
                tooltip: AppStrings.today,
                visualDensity: VisualDensity.compact,
                onPressed: onToday,
                icon: const AppIcon(Icons.today_rounded, size: 20),
              )
            else
              TextButton(
                onPressed: onToday,
                child: const Text(AppStrings.today),
              ),
          ],
        ],
      ),
    );
  }
}

/// Search box sized for toolbars.
class SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final double width;

  const SearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.width = 300,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isCompact(context) ? double.infinity : width,
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const AppIcon(Icons.search_rounded, size: 19),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

/// The one main action of a view: solid green.
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expand;

  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    // Bounded so the label can ellipsize even inside an unbounded Row.
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: expand ? double.infinity : 420),
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (icon != null)
              AppIcon(icon, size: 18),
            if (loading || icon != null) const SizedBox(width: 10),
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Loading / empty / error
// =============================================================================

/// Shimmering placeholder block.
class Skeleton extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const Skeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceHover,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (reduceMotion(context)) return box;
    return box
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 1, end: 0.45, duration: 900.ms);
  }
}

/// Placeholder for a whole dashboard section while it loads.
class SkeletonCard extends StatelessWidget {
  final double height;
  const SkeletonCard({super.key, this.height = 220});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: SizedBox(
        height: height - 40,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(width: 140, height: 18),
            SizedBox(height: 12),
            Skeleton(width: 220, height: 12),
            SizedBox(height: 20),
            Expanded(child: Skeleton(radius: AppRadius.md)),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final Color color;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Inside short cards use a compact layout; if even that is too tall,
        // scale down rather than overflow.
        final bounded = constraints.maxHeight.isFinite;
        final compact = bounded && constraints.maxHeight < 280;
        final width = math.min(440.0, constraints.maxWidth);
        final content = Padding(
          padding: EdgeInsets.all(compact ? 12 : 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.max(0, width - (compact ? 24 : 64)),
            ),
            child: _content(context, compact),
          ),
        );
        return Center(
          child: bounded
              ? FittedBox(fit: BoxFit.scaleDown, child: content)
              : content,
        );
      },
    );
  }

  Widget _content(BuildContext context, bool compact) {
    final colors = context.colors;
    final badge = compact ? 44.0 : 72.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: badge * 2,
          height: badge,
          child: CustomPaint(
            painter: _EmptyRibbonPainter(context.colors, color),
            child: Center(
              child: AppIcon(icon, size: badge * 0.46, color: colors.text),
            ),
          ),
        ),
        SizedBox(height: compact ? 10 : 18),
        Text(
          title,
          style: compact ? context.text.titleSmall : context.text.titleLarge,
          textAlign: TextAlign.center,
        ),
        if (message != null) ...[
          const SizedBox(height: 4),
          Text(
            message!,
            style: (compact ? context.text.bodySmall : context.text.bodyMedium)
                ?.copyWith(color: colors.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
        if (action != null) ...[SizedBox(height: compact ? 12 : 20), action!],
      ],
    );
  }
}

/// An hour rule with nothing on it, behind the icon of an [EmptyState].
class _EmptyRibbonPainter extends CustomPainter {
  final AppColors colors;
  final Color accent;
  _EmptyRibbonPainter(this.colors, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final hole = size.height * 0.36;
    for (var i = 0; i <= 24; i++) {
      final x = size.width * i / 24;
      if ((x - size.width / 2).abs() < hole) continue;
      final h = i % 6 == 0 ? 9.0 : 4.0;
      canvas.drawLine(
        Offset(x, mid - h),
        Offset(x, mid + h),
        Paint()
          ..strokeWidth = 1.5
          ..color = i == 18 ? accent : colors.border,
      );
    }
  }

  @override
  bool shouldRepaint(_EmptyRibbonPainter old) =>
      old.colors != colors || old.accent != accent;
}

class ErrorState extends StatelessWidget {
  final String title;
  final Object? error;
  final VoidCallback? onRetry;

  const ErrorState({
    super.key,
    this.title = 'Something went wrong',
    this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    var message = error?.toString();
    if (message != null && message.startsWith('Exception: ')) {
      message = message.substring(11);
    }
    return EmptyState(
      icon: Icons.cloud_off_rounded,
      color: AppColors.danger,
      title: title,
      message: message,
      action: onRetry == null
          ? null
          : FilledButton.icon(
              onPressed: onRetry,
              icon: const AppIcon(Icons.refresh_rounded, size: 18),
              label: const Text(AppStrings.tryAgain),
            ),
    );
  }
}

/// FutureBuilder with the app's loading and error states built in.
class AsyncView<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? loading;
  final VoidCallback? onRetry;

  const AsyncView({
    super.key,
    required this.future,
    required this.builder,
    this.loading,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snap) {
        if (snap.hasError) {
          return ErrorState(error: snap.error, onRetry: onRetry);
        }
        if (!snap.hasData) {
          return loading ?? const Center(child: CircularProgressIndicator());
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(
            key: ValueKey(snap.data.hashCode),
            child: builder(context, snap.data as T),
          ),
        );
      },
    );
  }
}
