import 'package:flutter/material.dart';

import 'ui_kit.dart';

/// The logo on the ink colour with a line of text under it. The native launch
/// screens show the same logo in the same place, so opening the app looks like
/// one continuous screen.
class BrandScreen extends StatelessWidget {
  final String title;
  final String? detail;

  /// Draws the ring in. Off right after a native launch screen, which already
  /// shows it complete.
  final bool animate;

  const BrandScreen({
    super.key,
    required this.title,
    this.detail,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: BrandPainter.ink,
    child: Stack(
      children: [
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              begin: animate && !reduceMotion(context) ? 0 : 1,
              end: 1,
            ),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOutCubic,
            builder: (context, t, _) => CustomPaint(
              size: const Size.square(120),
              painter: BrandPainter(tile: false, reveal: t),
            ),
          ),
        ),
        // Below the logo, which stays in the exact centre.
        Align(
          child: Transform.translate(
            offset: const Offset(0, 116),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.text.headlineMedium?.copyWith(
                    color: BrandPainter.paper,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    textAlign: TextAlign.center,
                    style: context.text.bodyLarge?.copyWith(
                      color: BrandPainter.paper.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Full-screen loading state.
class AppSplash extends StatelessWidget {
  final String? message;
  const AppSplash({super.key, this.message});

  @override
  Widget build(BuildContext context) => BrandScreen(
    title: 'Time Trak',
    detail: message ?? 'Loading your workspace…',
    animate: false,
  );
}

/// Full-screen notice (deactivated account, suspended company, errors…).
class NoticeScreen extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final List<Widget> actions;

  const NoticeScreen({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBackground(
      ruled: true,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconBadge(icon: icon, color: color, size: 56),
                  const SizedBox(height: 22),
                  Text(title, style: context.text.displayMedium),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    Wrap(spacing: 10, runSpacing: 10, children: actions),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
