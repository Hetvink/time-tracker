import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FocusPhase { idle, focus, rest }

/// A focus / rest countdown that runs app-wide and survives a page reload.
/// It is a personal aid only: tracked hours are not affected by it.
class FocusTimer extends ChangeNotifier {
  FocusTimer({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _restore();
  }

  final DateTime Function() _clock;
  Timer? _timer;
  bool _disposed = false;

  int _focusMinutes = 25;
  int _restMinutes = 5;
  FocusPhase _phase = FocusPhase.idle;
  DateTime? _endsAt; // while running
  Duration? _pausedLeft; // while paused
  int _completed = 0;
  String _completedDay = '';

  int get focusMinutes => _focusMinutes;
  int get restMinutes => _restMinutes;
  FocusPhase get phase => _phase;
  bool get isIdle => _phase == FocusPhase.idle;
  bool get isPaused => _pausedLeft != null;

  /// Focus rounds finished today.
  int get completedToday => _completedDay == _today ? _completed : 0;

  Duration get length => Duration(
    minutes: _phase == FocusPhase.rest ? _restMinutes : _focusMinutes,
  );

  Duration get left {
    if (isIdle) return length;
    final d = _pausedLeft ?? _endsAt!.difference(_clock());
    return d.isNegative ? Duration.zero : d;
  }

  double get progress => length.inMilliseconds == 0
      ? 0
      : 1 - left.inMilliseconds / length.inMilliseconds;

  String get _today => DateFormat('yyyy-MM-dd').format(_clock());

  void start() => _begin(FocusPhase.focus);

  void pause() {
    if (isIdle || isPaused) return;
    _pausedLeft = left;
    _endsAt = null;
    _changed();
  }

  void resume() {
    if (!isPaused) return;
    _endsAt = _clock().add(_pausedLeft!);
    _pausedLeft = null;
    _changed();
  }

  void stop() {
    _phase = FocusPhase.idle;
    _endsAt = null;
    _pausedLeft = null;
    _changed();
  }

  /// Ends the current phase early. A skipped focus round is not counted.
  void skip() =>
      _begin(_phase == FocusPhase.focus ? FocusPhase.rest : FocusPhase.focus);

  void setLengths({int? focus, int? rest}) {
    _focusMinutes = focus ?? _focusMinutes;
    _restMinutes = rest ?? _restMinutes;
    _changed();
  }

  void _begin(FocusPhase phase) {
    _phase = phase;
    _pausedLeft = null;
    _endsAt = _clock().add(length);
    _changed();
  }

  /// Advances the phase when its time is up. Visible for tests.
  @visibleForTesting
  void tick() {
    if (isIdle || isPaused) return;
    if (left > Duration.zero) return _notify();
    if (_phase == FocusPhase.focus) {
      if (_completedDay != _today) _completed = 0;
      _completedDay = _today;
      _completed++;
      SystemSound.play(SystemSoundType.alert);
      _begin(FocusPhase.rest);
    } else {
      // Starting the next round stays a decision, not an ambush.
      SystemSound.play(SystemSoundType.alert);
      stop();
    }
  }

  void _changed() {
    _timer?.cancel();
    _timer = isIdle || isPaused
        ? null
        : Timer.periodic(const Duration(seconds: 1), (_) => tick());
    _notify();
    _save();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
        'focus_timer',
        [
          _focusMinutes,
          _restMinutes,
          _phase.name,
          _endsAt?.millisecondsSinceEpoch ?? '',
          _pausedLeft?.inSeconds ?? '',
          _completed,
          _completedDay,
        ].join('|'),
      );
    } catch (e) {
      debugPrint('[Focus] could not save: $e');
    }
  }

  Future<void> _restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      final v = p.getString('focus_timer')?.split('|');
      if (v == null || v.length != 7 || _disposed || !isIdle) return;
      _focusMinutes = int.parse(v[0]);
      _restMinutes = int.parse(v[1]);
      _completed = int.parse(v[5]);
      _completedDay = v[6];
      final ends = int.tryParse(v[3]);
      final paused = int.tryParse(v[4]);
      if (paused != null) {
        _pausedLeft = Duration(seconds: paused);
        _phase = FocusPhase.values.byName(v[2]);
      } else if (ends != null) {
        final at = DateTime.fromMillisecondsSinceEpoch(ends);
        // A round that ran out while the app was closed is dropped.
        if (at.isAfter(_clock())) {
          _endsAt = at;
          _phase = FocusPhase.values.byName(v[2]);
        }
      }
      _changed();
    } catch (e) {
      debugPrint('[Focus] could not restore: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
