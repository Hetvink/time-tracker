import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'motion.dart';

/// Position of a stop-to-go second hand (0..60) at [now].
double stopToGoSecond(DateTime now) {
  final s = now.second + now.millisecond / 1000;
  return math.min(60, s / 58.5 * 60);
}

/// Paints a classic 12-hour station clock.
class StationClockPainter extends CustomPainter {
  final DateTime time;
  final double second;
  final Color face;
  final Color ink;

  /// Minute ticks are left out at small sizes, where they would blur.
  final bool detailed;

  const StationClockPainter({
    required this.time,
    required this.second,
    required this.face,
    required this.ink,
    this.detailed = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    Offset at(double turn, double radius) =>
        c +
        Offset(math.sin(turn * 2 * math.pi), -math.cos(turn * 2 * math.pi)) *
            radius;
    void line(double turn, double a, double b, double w, Color color) =>
        canvas.drawLine(
          at(turn, a * r),
          at(turn, b * r),
          Paint()
            ..color = color
            ..strokeWidth = w * r,
        );

    canvas.drawCircle(c, r * 0.96, Paint()..color = face);
    canvas.drawCircle(
      c,
      r * 0.94,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * (detailed ? 0.045 : 0.1),
    );
    if (detailed) {
      for (var i = 0; i < 60; i++) {
        if (i % 5 != 0) line(i / 60, 0.78, 0.85, 0.022, ink);
      }
    }
    for (var i = 0; i < 12; i++) {
      if (!detailed && i % 3 != 0) continue;
      line(
        i / 12,
        detailed ? 0.62 : 0.6,
        detailed ? 0.85 : 0.78,
        detailed ? 0.06 : 0.12,
        ink,
      );
    }
    final minute = time.minute.toDouble();
    line(
      (time.hour % 12 + minute / 60) / 12,
      -0.16,
      0.5,
      detailed ? 0.1 : 0.15,
      ink,
    );
    line(minute / 60, -0.16, 0.76, detailed ? 0.08 : 0.12, ink);

    line(second / 60, -0.24, 0.8, 0.022, AppColors.now);
    canvas.drawCircle(c, r * 0.055, Paint()..color = AppColors.now);
  }

  @override
  bool shouldRepaint(StationClockPainter old) =>
      old.time != time ||
      old.second != second ||
      old.face != face ||
      old.ink != ink;
}

/// One coloured stretch of a day.
class DaySpan {
  final DateTime start;
  final DateTime end;
  final Color color;
  final String? label;
  const DaySpan(this.start, this.end, this.color, {this.label});
}

/// The day as a 24-hour dial: midnight at the top, sessions drawn where they
/// happened, a red hand at the current time and [child] in the middle.
class StationDial extends StatelessWidget {
  final DateTime day;
  final List<DaySpan> spans;
  final double size;
  final Widget child;

  const StationDial({
    super.key,
    required this.day,
    required this.spans,
    required this.child,
    this.size = 280,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = DateTime.now();
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
        child: Center(child: child),
        builder: (context, t, child) => CustomPaint(
          painter: _DialPainter(
            day: DateUtils.dateOnly(day),
            spans: spans,
            now: DateUtils.isSameDay(day, now) ? now : null,
            reveal: t,
            colors: colors,
            label: context.text.bodySmall!.copyWith(
              fontSize: size * 0.043,
              color: colors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final DateTime day;
  final List<DaySpan> spans;
  final DateTime? now;
  final double reveal;
  final AppColors colors;
  final TextStyle label;

  _DialPainter({
    required this.day,
    required this.spans,
    required this.now,
    required this.reveal,
    required this.colors,
    required this.label,
  });

  double _turn(DateTime t) =>
      (t.difference(day).inSeconds / 86400).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    Offset at(double turn, double radius) =>
        c +
        Offset(math.sin(turn * 2 * math.pi), -math.cos(turn * 2 * math.pi)) *
            radius;

    // Hour ticks every quarter hour, numerals every three hours.
    for (var i = 0; i < 96; i++) {
      final hour = i % 4 == 0;
      canvas.drawLine(
        at(i / 96, r * (hour ? 0.80 : 0.825)),
        at(i / 96, r * 0.85),
        Paint()
          ..color = hour ? colors.textMuted : colors.border
          ..strokeWidth = hour ? 1.6 : 1,
      );
    }
    for (var h = 0; h < 24; h += 3) {
      final p = TextPainter(
        text: TextSpan(text: '$h', style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(canvas, at(h / 24, r * 0.93) - Offset(p.width / 2, p.height / 2));
    }

    // Track and sessions
    final ring = Rect.fromCircle(center: c, radius: r * 0.71);
    final stroke = r * 0.12;
    Paint arc(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawArc(ring, 0, 2 * math.pi, false, arc(colors.surfaceAlt));
    for (final s in spans) {
      final a = _turn(s.start);
      final b = math.min(_turn(s.end), reveal);
      if (b <= a) continue;
      canvas.drawArc(
        ring,
        a * 2 * math.pi - math.pi / 2,
        math.max(0.008, (b - a) * 2 * math.pi),
        false,
        arc(s.color),
      );
    }

    // Now
    if (now != null) {
      final t = _turn(now!);
      canvas.drawLine(
        at(t, r * 0.60),
        at(t, r * 0.87),
        Paint()
          ..color = AppColors.now
          ..strokeWidth = 2.4,
      );
      canvas.drawCircle(at(t, r * 0.60), 4.5, Paint()..color = AppColors.now);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.reveal != reveal ||
      old.now != now ||
      old.spans != spans ||
      old.colors != colors;
}

/// A day as a thin horizontal strip between [fromHour] and [toHour].
class DayRibbon extends StatelessWidget {
  final DateTime day;
  final List<DaySpan> spans;
  final int fromHour;
  final int toHour;
  final double height;

  const DayRibbon({
    super.key,
    required this.day,
    required this.spans,
    this.fromHour = 0,
    this.toHour = 24,
    this.height = 18,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => CustomPaint(
        size: Size(double.infinity, height),
        painter: _RibbonPainter(
          day: DateUtils.dateOnly(day),
          spans: spans,
          from: fromHour,
          to: toHour,
          now: DateUtils.isSameDay(day, now) ? now : null,
          reveal: t,
          colors: context.colors,
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  final DateTime day;
  final List<DaySpan> spans;
  final int from;
  final int to;
  final DateTime? now;
  final double reveal;
  final AppColors colors;

  _RibbonPainter({
    required this.day,
    required this.spans,
    required this.from,
    required this.to,
    required this.now,
    required this.reveal,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double x(DateTime t) =>
        ((t.difference(day).inSeconds / 3600 - from) / (to - from)).clamp(
          0.0,
          1.0,
        ) *
        size.width;
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.surfaceAlt);
    for (final s in spans) {
      final a = x(s.start), b = math.min(x(s.end), size.width * reveal);
      if (b <= a) continue;
      canvas.drawRect(
        Rect.fromLTRB(a, 0, math.max(a + 1.5, b), size.height),
        Paint()..color = s.color,
      );
    }
    final step = to - from <= 12 ? 1 : 3;
    for (var h = from + step; h < to; h += step) {
      final dx = (h - from) / (to - from) * size.width;
      canvas.drawLine(
        Offset(dx, 0),
        Offset(dx, size.height),
        Paint()
          ..color = colors.surface.withValues(alpha: 0.55)
          ..strokeWidth = 1,
      );
    }
    if (now != null) {
      final dx = x(now!);
      canvas.drawRect(
        Rect.fromLTRB(dx - 1, -3, dx + 1, size.height + 3),
        Paint()..color = AppColors.now,
      );
    }
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.reveal != reveal ||
      old.spans != spans ||
      old.now != now ||
      old.from != from ||
      old.to != to ||
      old.colors != colors;
}

/// Hour numerals aligned with a [DayRibbon] of the same range.
class RibbonAxis extends StatelessWidget {
  final int fromHour;
  final int toHour;
  const RibbonAxis({super.key, this.fromHour = 0, this.toHour = 24});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 16,
    child: LayoutBuilder(
      builder: (context, c) {
        final hours = toHour - fromHour;
        final step = c.maxWidth / hours * 3 < 28 ? 6 : 3;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (var h = fromHour; h <= toHour; h += step)
              Positioned(
                left: (h - fromHour) / hours * c.maxWidth - 12,
                width: 24,
                child: Text(
                  '$h',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall?.copyWith(fontSize: 11),
                ),
              ),
          ],
        );
      },
    ),
  );
}
