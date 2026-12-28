import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The Time Trak logo: a day dial with work, a break and a hand at "now".
/// Same geometry as the app icons (`assets/icon/make_icons.py`).
class BrandMark extends StatelessWidget {
  final double size;

  /// Draws the dark tile behind the dial. Leave it out on dark surfaces.
  final bool tile;

  const BrandMark({super.key, this.size = 56, this.tile = true});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Time Trak',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: BrandPainter(tile: tile)),
    ),
  );
}

class BrandPainter extends CustomPainter {
  final bool tile;

  /// How much of the day has been drawn, 0 to 1. The red hand leads it.
  final double reveal;

  const BrandPainter({required this.tile, this.reveal = 1});

  static const ink = Color(0xFF161A18);
  static const paper = _paper;
  static const _paper = Color(0xFFF3F4EF);
  static const _track = Color(0xFF424B46);
  static const _green = Color(0xFF2FA77A);
  static const _amber = Color(0xFFE09A2E);
  static const _red = Color(0xFFE44836);

  static const _workEnd = 0.56, _breakEnd = 0.70, _gap = 0.014;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    if (tile) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(math.min(s * 0.2, AppRadius.xl)),
        ),
        Paint()..color = ink,
      );
    }
    final outer = s * (tile ? 0.38 : 0.5);
    final width = outer * 0.30;
    final ring = Rect.fromCircle(center: c, radius: outer - width / 2);
    void arc(double a, double b, Color color) => canvas.drawArc(
      ring,
      (a + _gap) * 2 * math.pi - math.pi / 2,
      (b - a - 2 * _gap) * 2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
    final now = _breakEnd * reveal;
    if (reveal < 1) {
      arc(0, 1, _track);
    } else {
      arc(_breakEnd, 1, _track);
    }
    if (now > 2 * _gap) arc(0, math.min(now, _workEnd), _green);
    if (now > _workEnd + 2 * _gap) arc(_workEnd, now, _amber);

    void hand(double turn, Color color) {
      final a = turn * 2 * math.pi;
      canvas.drawLine(
        c,
        c + Offset(math.sin(a), -math.cos(a)) * outer * 0.50,
        Paint()
          ..color = color
          ..strokeCap = StrokeCap.round
          ..strokeWidth = outer * 0.15,
      );
    }

    hand(0, _paper);
    hand(now, _red);
    canvas.drawCircle(c, outer * 0.125, Paint()..color = _paper);
  }

  @override
  bool shouldRepaint(BrandPainter old) =>
      old.tile != tile || old.reveal != reveal;
}
