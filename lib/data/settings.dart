import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// What this phone remembers about how the app is used, whoever is signed in.
class Settings extends ChangeNotifier {
  Settings(this._storage)
    : _theme = ThemeMode.values.asNameMap()[_storage.getString(_themeKey)] ?? ThemeMode.system,
      _hasSeenIntro = _storage.getBool(_introKey) ?? false;

  static const _themeKey = 'theme';
  static const _introKey = 'intro_seen';

  final SharedPreferences _storage;
  ThemeMode _theme;
  bool _hasSeenIntro;

  ThemeMode get theme => _theme;
  set theme(ThemeMode value) {
    if (value == _theme) return;
    _theme = value;
    _storage.setString(_themeKey, value.name).ignore();
    notifyListeners();
  }

  bool get hasSeenIntro => _hasSeenIntro;
  void finishIntro() {
    if (_hasSeenIntro) return;
    _hasSeenIntro = true;
    _storage.setBool(_introKey, true).ignore();
  }
}
