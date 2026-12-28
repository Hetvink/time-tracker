import 'package:flutter/foundation.dart';

/// Shell destinations. The desktop tracker only uses [dashboard] and
/// [desktopSettings].
abstract final class NavIndex {
  static const dashboard = 0;
  static const activity = 1;
  static const timesheet = 2;
  static const settings = 4;
  static const team = 5;
  static const platformAdmin = 6;

  static const desktopSettings = 2;
}

class NavigationProvider extends ChangeNotifier {
  int _selectedIndex = NavIndex.dashboard;
  DateTime? _day;
  String? _userId;

  int get selectedIndex => _selectedIndex;

  /// Day the activity page should open on, or null for its overview.
  DateTime? get day => _day;

  void selectIndex(int index) {
    if (_selectedIndex != index || _day != null) {
      _selectedIndex = index;
      _day = null;
      notifyListeners();
    }
  }

  /// Back to the dashboard.
  void reset() => selectIndex(NavIndex.dashboard);

  /// Every new session starts on the dashboard. Called from a
  /// ChangeNotifierProxyProvider during build, so it must not notify.
  void onUserChanged(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    _day = null;
    _selectedIndex = NavIndex.dashboard;
  }

  /// Opens the activity page on one day.
  void openDay(DateTime day) {
    _selectedIndex = NavIndex.activity;
    _day = DateTime(day.year, day.month, day.day);
    notifyListeners();
  }
}
