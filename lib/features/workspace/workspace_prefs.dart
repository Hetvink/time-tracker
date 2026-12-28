import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the user rates an app for their own work.
enum AppKind {
  focus('Focus work'),
  neutral('Neutral'),
  distraction('Distraction');

  final String label;
  const AppKind(this.label);
}

/// Personal choices that shape the reports: which weekdays count, how apps
/// are rated and notes on days. Stored on this device, separately per user.
class WorkspacePrefs extends ChangeNotifier {
  static const defaultWorkdays = {1, 2, 3, 4, 5};

  String? _userId;
  Set<int> _workdays = defaultWorkdays;
  Map<String, AppKind> _kinds = {};
  Map<String, String> _notes = {};

  Set<int> get workdays => _workdays;
  bool isWorkday(DateTime day) => _workdays.contains(day.weekday);
  AppKind kindOf(String app) => _kinds[app] ?? AppKind.neutral;
  bool get hasRatings => _kinds.isNotEmpty;
  String noteFor(DateTime day) => _notes[_dayKey(day)] ?? '';

  static String _dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  String _key(String name) => 'workspace.$_userId.$name';

  /// Called from a proxy provider during build, so it only notifies later.
  void onUserChanged(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    _workdays = defaultWorkdays;
    _kinds = {};
    _notes = {};
    if (userId != null) _restore(userId);
  }

  Future<void> _restore(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (userId != _userId) return; // switched account meanwhile
      final days = prefs.getStringList(_key('workdays'));
      if (days != null) _workdays = days.map(int.parse).toSet();
      final kinds = prefs.getString(_key('apps'));
      if (kinds != null) {
        _kinds = (jsonDecode(kinds) as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, AppKind.values.byName(v as String)),
        );
      }
      final notes = prefs.getString(_key('notes'));
      if (notes != null) {
        _notes = (jsonDecode(notes) as Map<String, dynamic>)
            .cast<String, String>();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('[Workspace] could not restore preferences: $e');
    }
  }

  Future<void> _save(Future<void> Function(SharedPreferences p) write) async {
    notifyListeners();
    if (_userId == null) return;
    await write(await SharedPreferences.getInstance());
  }

  /// Adds or removes a weekday (1 = Monday). At least one always stays.
  Future<void> toggleWorkday(int weekday) async {
    final next = {..._workdays};
    if (!next.remove(weekday)) next.add(weekday);
    if (next.isEmpty) return;
    _workdays = next;
    final list = [for (final d in next) '$d'];
    await _save((p) => p.setStringList(_key('workdays'), list));
  }

  Future<void> rateApp(String app, AppKind kind) async {
    _kinds = {..._kinds};
    kind == AppKind.neutral ? _kinds.remove(app) : _kinds[app] = kind;
    final json = jsonEncode(_kinds.map((k, v) => MapEntry(k, v.name)));
    await _save((p) => p.setString(_key('apps'), json));
  }

  Future<void> setNote(DateTime day, String text) async {
    _notes = {..._notes};
    final note = text.trim();
    note.isEmpty ? _notes.remove(_dayKey(day)) : _notes[_dayKey(day)] = note;
    final json = jsonEncode(_notes);
    await _save((p) => p.setString(_key('notes'), json));
  }
}
