import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/platform_config.dart';
import 'splash.dart';
import 'ui_kit.dart';

/// Greets the user with the logo when they come back to the app after a while.
/// Short trips to another app or tab do not trigger it, and a tap skips it.
class ResumeScreen extends StatefulWidget {
  final Widget child;

  /// How long the app must have been out of sight.
  final Duration? after;
  final DateTime Function() clock;

  const ResumeScreen({
    super.key,
    required this.child,
    this.after,
    this.clock = DateTime.now,
  });

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;
  Timer? _timer;
  bool _visible = false;

  // Desktop windows and browser tabs are hidden far more often than phones.
  Duration get _after =>
      widget.after ??
      (PlatformConfig.isMobile
          ? const Duration(seconds: 30)
          : const Duration(minutes: 10));

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = widget.clock(),
      onShow: _onShow,
    );
  }

  void _onShow() {
    final since = _hiddenAt;
    _hiddenAt = null;
    if (since == null || widget.clock().difference(since) < _after) return;
    setState(() => _visible = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1300), _dismiss);
  }

  void _dismiss() {
    _timer?.cancel();
    if (mounted) setState(() => _visible = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      AnimatedSwitcher(
        // Appears at once, so the old page does not flash first.
        duration: Duration.zero,
        reverseDuration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        child: _visible
            ? GestureDetector(
                key: const ValueKey('resume'),
                onTap: _dismiss,
                child: BrandScreen(
                  title: 'Welcome back',
                  detail: DateFormat('EEEE, d MMMM').format(widget.clock()),
                ),
              )
            : const SizedBox.shrink(),
      ),
    ],
  );
}
