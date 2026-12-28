// Logic behind the focus timer, workspace preferences, command palette dates
// and the report maths added with them.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:time_trak/core/widgets/resume_screen.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';
import 'package:time_trak/features/focus/focus_timer.dart';
import 'package:time_trak/features/insights/data/insights.dart';
import 'package:time_trak/features/insights/presentation/day_extras.dart';
import 'package:time_trak/features/insights/presentation/day_spans.dart';
import 'package:time_trak/features/insights/presentation/my_activity_page.dart';
import 'package:time_trak/features/workspace/workspace_prefs.dart';
import 'package:time_trak/routes/command_palette.dart';
import 'package:time_trak/routes/navigation_provider.dart';

import 'support/ui_fakes.dart' as fakes;

SessionInfo _session(DateTime start, DateTime end, {bool open = false}) =>
    SessionInfo(
      id: '$start',
      start: start,
      end: end,
      isOpen: open,
      checkInSource: 'manualUser',
      checkOutSource: null,
      breaks: const [],
      sleep: const [],
      workIntervals: [TimeSpan(start, end)],
    );

Insights _insights(
  List<SessionInfo> sessions, {
  required DateTime from,
  required DateTime to,
  DateTime? at,
}) => Insights(
  from: from,
  to: to,
  sessions: sessions,
  activities: const [],
  computedAt: at ?? to,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('parseDay', () {
    final now = DateTime(2026, 3, 10, 15);
    test('reads relative, named, numeric and ISO days', () {
      expect(parseDay('today', now), DateTime(2026, 3, 10));
      expect(parseDay('Yesterday', now), DateTime(2026, 3, 9));
      expect(parseDay('2 mar', now), DateTime(2026, 3, 2));
      expect(parseDay('5/1', now), DateTime(2026, 1, 5));
      expect(parseDay('2025-12-31', now), DateTime(2025, 12, 31));
    });
    test('takes the last occurrence when no year is given', () {
      expect(parseDay('12 dec', now), DateTime(2025, 12, 12));
    });
    test('rejects impossible, future and unrelated input', () {
      expect(parseDay('31 feb', now), isNull);
      expect(parseDay('11 mar 2026', now), isNull);
      expect(parseDay('team', now), isNull);
      expect(parseDay('', now), isNull);
    });
  });

  group('FocusTimer', () {
    test('counts a finished round, rests, then waits', () async {
      var now = DateTime(2026, 1, 5, 9);
      final t = FocusTimer(clock: () => now);
      await Future<void>.delayed(Duration.zero);
      t.start();
      expect(t.left, const Duration(minutes: 25));
      now = now.add(const Duration(minutes: 25));
      t.tick();
      expect(t.phase, FocusPhase.rest);
      expect(t.completedToday, 1);
      now = now.add(const Duration(minutes: 5));
      t.tick();
      expect(t.isIdle, isTrue);
      t.dispose();
    });

    test('does not lose time while paused or count a skipped round', () async {
      var now = DateTime(2026, 1, 5, 9);
      final t = FocusTimer(clock: () => now);
      await Future<void>.delayed(Duration.zero);
      t.start();
      now = now.add(const Duration(minutes: 10));
      t.pause();
      now = now.add(const Duration(hours: 1));
      expect(t.left, const Duration(minutes: 15));
      t.resume();
      expect(t.left, const Duration(minutes: 15));
      t.skip();
      expect(t.phase, FocusPhase.rest);
      expect(t.completedToday, 0);
      t.dispose();
    });

    test('continues a running round after a restart', () async {
      final now = DateTime(2026, 1, 5, 9);
      final a = FocusTimer(clock: () => now);
      await Future<void>.delayed(Duration.zero);
      a.start();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      a.dispose();
      final b = FocusTimer(clock: () => now.add(const Duration(minutes: 5)));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.phase, FocusPhase.focus);
      expect(b.left, const Duration(minutes: 20));
      b.dispose();
    });
  });

  test('WorkspacePrefs keeps each user apart and one working day', () async {
    final p = WorkspacePrefs()..onUserChanged('a');
    await p.rateApp('Slack', AppKind.distraction);
    await p.setNote(DateTime(2026, 1, 5), ' shipped ');
    for (var d = 1; d <= 5; d++) {
      await p.toggleWorkday(d);
    }
    expect(p.workdays, hasLength(1));

    p.onUserChanged('b');
    expect(p.kindOf('Slack'), AppKind.neutral);
    expect(p.workdays, WorkspacePrefs.defaultWorkdays);

    p.onUserChanged('a');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(p.kindOf('Slack'), AppKind.distraction);
    expect(p.noteFor(DateTime(2026, 1, 5)), 'shipped');
  });

  test('a weekend off does not break the streak', () {
    final today = DateUtils.dateOnly(DateTime.now());
    DateTime ago(int n) => DateTime(today.year, today.month, today.day - n);
    // Work on every day of the last two weeks except Saturdays and Sundays.
    final worked = [
      for (var n = 0; n < 14; n++)
        if (ago(n).weekday < 6) ago(n),
    ];
    final i = _insights(
      [
        for (final d in worked)
          _session(
            d.add(const Duration(hours: 9)),
            d.add(const Duration(hours: 17)),
          ),
      ],
      from: ago(13),
      to: DateTime(today.year, today.month, today.day + 1),
    );
    expect(i.streakOver(WorkspacePrefs.defaultWorkdays), worked.length);
  });

  test('a silent tracker is not shown as working', () {
    final now = DateTime.utc(2026, 1, 5, 12);
    Insights heard(Duration ago) {
      final s = SessionInfo.fromRow({
        'id': 1,
        'check_in_time_utc': '2026-01-05T09:00:00Z',
        'is_closed': false,
        'last_seen_time': now.subtract(ago).toIso8601String(),
      }, now)!;
      final day = DateUtils.dateOnly(s.start);
      return _insights(
        [s],
        from: day,
        to: DateTime(day.year, day.month, day.day + 1),
        at: now,
      );
    }

    expect(heard(const Duration(minutes: 5)).isWorkingNow, isTrue);
    final silent = heard(const Duration(hours: 1));
    expect(silent.isWorkingNow, isFalse);
    expect(silent.liveSession!.isStale, isTrue);
    expect(silent.liveSession!.span, const Duration(hours: 2));
  });

  test('hourWindow covers all spans and has a sensible default', () {
    final d = DateTime(2026, 1, 5);
    DaySpan span(int a, int b) => DaySpan(
      d.add(Duration(hours: a)),
      d.add(Duration(hours: b)),
      AppColors.primary,
    );
    expect(hourWindow([(d, const [])]), (8, 18));
    final (from, to) = hourWindow([
      (d, [span(6, 22)]),
    ]);
    expect(from <= 6 && to >= 22, isTrue);
    final (a, b) = hourWindow([
      (d, [span(0, 24)]),
    ]);
    expect((a, b), (0, 24));
  });

  test('day summary is plain text with the note', () {
    final d = DateTime(2026, 1, 5);
    final i = _insights(
      [
        _session(
          d.add(const Duration(hours: 9)),
          d.add(const Duration(hours: 17)),
        ),
      ],
      from: d,
      to: DateTime(2026, 1, 6),
    );
    final text = daySummary(i, d, note: 'Demo went well');
    expect(text, contains('Monday, 5 January 2026'));
    expect(text, contains('Worked 8h 00m'));
    expect(text, contains('Note: Demo went well'));
  });

  test('a theme picked at start is not undone by the saved one', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
    final t = ThemeController();
    await t.setMode(ThemeMode.dark);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(t.mode, ThemeMode.dark);
  });

  testWidgets('opening a day lands on that day in My activity', (t) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      fakes.fakeApp(
        page: fakes.fakeShell(const MyActivityPage(), index: NavIndex.activity),
        prefs: prefs,
        theme: ThemeController(),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    final day = DateTime(2026, 6, 10);
    final context = t.element(find.byType(MyActivityPage));
    Provider.of<NavigationProvider>(context, listen: false).openDay(day);
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Day note'), findsOneWidget);
    expect(find.textContaining('10 Jun'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('Ctrl+K searches, and Enter runs the marked command', (t) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final prefs = await SharedPreferences.getInstance();
    final theme = ThemeController();
    await theme.setMode(ThemeMode.dark);
    await t.pumpWidget(
      fakes.fakeApp(
        page: fakes.fakeShell(const MyActivityPage(), index: NavIndex.activity),
        prefs: prefs,
        theme: theme,
      ),
    );
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));

    Future<void> palette(String query) async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyK);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await t.pump(const Duration(milliseconds: 400));
      await t.enterText(find.byType(TextField).last, query);
      await t.pump();
    }

    await palette('light theme');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump(const Duration(milliseconds: 500));
    expect(theme.mode, ThemeMode.light);

    await palette('grace');
    expect(find.text('Grace Hopper'), findsWidgets);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 400));
    await palette('yesterday');
    await t.testTextInput.receiveAction(TextInputAction.done);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Day note'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('reopen screen shows after a long absence only', (t) async {
    var now = DateTime(2026, 1, 5, 9);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ResumeScreen(
          after: const Duration(minutes: 10),
          clock: () => now,
          child: const Text('page'),
        ),
      ),
    );
    Future<void> leaveFor(Duration d) async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      now = now.add(d);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pump();
      await t.pump(const Duration(milliseconds: 20));
    }

    await leaveFor(const Duration(minutes: 1));
    expect(find.text('Welcome back'), findsNothing);

    await leaveFor(const Duration(minutes: 11));
    expect(find.text('Welcome back'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1400));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Welcome back'), findsNothing);

    await leaveFor(const Duration(hours: 1));
    await t.tap(find.text('Welcome back'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });
}
