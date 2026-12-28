import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/app_theme.dart';
import 'station_dial.dart';

/// True when the OS or the app setting asks for reduced motion; everything
/// that moves on its own honours it.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

// -----------------------------------------------------------------------------
// Press feedback
// -----------------------------------------------------------------------------

/// Makes a card tappable: hovering shows the outline, pressing settles it by
/// a hair, and keyboard focus is visible.
class PressCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const PressCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.lg)),
  });

  @override
  State<PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<PressCard> {
  bool _hot = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    final duration = reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);
    return Semantics(
      button: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hot = v),
        onShowFocusHighlight: (v) => setState(() => _hot = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap!(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          child: AnimatedScale(
            scale: _down ? 0.985 : 1,
            duration: duration,
            child: AnimatedContainer(
              duration: duration,
              foregroundDecoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                border: Border.all(
                  color: _hot ? context.colors.text : Colors.transparent,
                  width: 1.4,
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Brand
// -----------------------------------------------------------------------------

/// A working station clock. The second hand sweeps the dial in 58.5 seconds,
/// then waits at twelve for the minute to turn.
class StationClock extends StatefulWidget {
  final double size;
  const StationClock({super.key, this.size = 220});

  @override
  State<StationClock> createState() => _StationClockState();
}

class _StationClockState extends State<StationClock>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => _now.value = DateTime.now());
  final _now = ValueNotifier(DateTime.now());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = reduceMotion(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _now.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: ValueListenableBuilder<DateTime>(
          valueListenable: _now,
          builder: (context, now, _) => CustomPaint(
            painter: StationClockPainter(
              time: now,
              second: stopToGoSecond(now),
              face: colors.surface,
              ink: colors.text,
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Page background
// -----------------------------------------------------------------------------

/// Plain page colour; with [ruled] a faint hour rule runs down the page.
class PageBackground extends StatelessWidget {
  final Widget child;
  final bool ruled;
  const PageBackground({super.key, required this.child, this.ruled = false});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.background,
    child: ruled
        ? CustomPaint(
            painter: _RulePainter(context.colors.border),
            child: child,
          )
        : child,
  );
}

class _RulePainter extends CustomPainter {
  final Color color;
  _RulePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    // One tick per quarter hour down the left edge, longer on the hour.
    const n = 96;
    for (var i = 1; i < n; i++) {
      final y = size.height * i / n;
      final w = i % 4 == 0 ? 18.0 : 8.0;
      canvas.drawLine(Offset(0, y), Offset(w, y), paint);
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) => old.color != color;
}

// -----------------------------------------------------------------------------
// Live dot
// -----------------------------------------------------------------------------

/// Dot for "live" states with a slow outgoing ring.
class PulseDot extends StatefulWidget {
  final Color color;
  final double size;

  const PulseDot({super.key, required this.color, this.size = 8});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size * 2.2),
      painter: _PulsePainter(_c, widget.color, widget.size / 2),
    ),
  );
}

class _PulsePainter extends CustomPainter {
  final Animation<double> t;
  final Color color;
  final double r;
  _PulsePainter(this.t, this.color, this.r) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, r, Paint()..color = color);
    if (t.value == 0) return;
    canvas.drawCircle(
      c,
      r * (1 + 1.2 * Curves.easeOut.transform(t.value)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: (1 - t.value) * 0.7),
    );
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.color != color || old.r != r;
}

// -----------------------------------------------------------------------------
// Split-flap clock
// -----------------------------------------------------------------------------

/// HH:MM:SS as a departure-board split-flap display: when a digit changes,
/// its top half falls to reveal the next one.
class FlipClock extends StatelessWidget {
  final Duration duration;
  final double digitSize;

  const FlipClock({super.key, required this.duration, this.digitSize = 56});

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final parts = [
      two(duration.inHours.clamp(0, 99)),
      two(duration.inMinutes.remainder(60)),
      two(duration.inSeconds.remainder(60)),
    ];
    const labels = ['hours', 'min', 'sec'];
    return Semantics(
      label: '${parts[0]} hours ${parts[1]} minutes',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var p = 0; p < 3; p++) ...[
              if (p > 0) SizedBox(width: digitSize * 0.24),
              Column(
                children: [
                  Row(
                    children: [
                      for (var d = 0; d < 2; d++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: _Flap(digit: parts[p][d], size: digitSize),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(labels[p], style: context.text.bodySmall),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Flap extends StatefulWidget {
  final String digit;
  final double size;
  const _Flap({required this.digit, required this.size});

  @override
  State<_Flap> createState() => _FlapState();
}

class _FlapState extends State<_Flap> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: 1,
  );
  late String _from = widget.digit;

  @override
  void didUpdateWidget(_Flap old) {
    super.didUpdateWidget(old);
    if (old.digit == widget.digit) return;
    _from = old.digit;
    reduceMotion(context) ? _c.value = 1 : _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _half(String digit, {required bool top}) {
    final s = widget.size;
    return ClipRect(
      child: Align(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: Container(
          width: s * 0.74,
          height: s * 1.2,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: top ? const Color(0xFF232826) : const Color(0xFF1B1F1D),
            borderRadius: BorderRadius.circular(s * 0.07),
          ),
          child: Text(
            digit,
            style: AppTheme.figures(
              size: s,
              color: const Color(0xFFF3F4EF),
            ).copyWith(height: 1),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      final v = Curves.easeIn.transform(_c.value);
      final to = widget.digit;
      Matrix4 fold(double a) => Matrix4.identity()
        ..setEntry(3, 2, 0.004)
        ..rotateX(a);
      return Column(
        children: [
          Stack(
            children: [
              _half(to, top: true),
              if (v < 0.5)
                Transform(
                  alignment: Alignment.bottomCenter,
                  transform: fold(-v * 3.14159),
                  child: _half(_from, top: true),
                ),
            ],
          ),
          const SizedBox(height: 1.5),
          Stack(
            children: [
              _half(v < 1 ? _from : to, top: false),
              if (v >= 0.5)
                Transform(
                  alignment: Alignment.topCenter,
                  transform: fold((1 - v) * 3.14159),
                  child: _half(to, top: false),
                ),
            ],
          ),
        ],
      );
    },
  );
}
