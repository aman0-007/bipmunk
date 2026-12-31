import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'models.dart';

/// The signed-in person and their tokens, kept in the phone's secure storage.
class Session extends ChangeNotifier {
  Session([this._storage = const FlutterSecureStorage()]);

  static const _key = 'session';
  final FlutterSecureStorage _storage;

  String? _accessToken;
  String? _refreshToken;
  User? _user;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  /// Null when signed out.
  User? get user => _user;

  Future<void> load() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved != null) _set(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Unreadable, for example after restoring the phone from a backup: sign in again.
      await _write(null);
    }
  }

  Future<void> save(Map<String, dynamic> tokens) async {
    _set(tokens);
    notifyListeners();
    await _write(jsonEncode({'accessToken': _accessToken, 'refreshToken': _refreshToken}));
  }

  Future<void> clear() async {
    _accessToken = _refreshToken = _user = null;
    notifyListeners();
    await _write(null);
  }

  void _set(Map<String, dynamic> tokens) {
    final accessToken = tokens['accessToken'] as String;
    _user = _readUser(accessToken);
    _accessToken = accessToken;
    _refreshToken = tokens['refreshToken'] as String;
  }

  // Writes go one after another, so a sign-out is never overtaken by an earlier save.
  Future<void> _lastWrite = Future.value();
  Future<void> _write(String? value) => _lastWrite = _lastWrite.then((_) async {
    try {
      value == null
          ? await _storage.delete(key: _key)
          : await _storage.write(key: _key, value: value);
    } catch (error) {
      // The session then lasts until the app is closed.
      debugPrint('Could not store the session: $error');
    }
  });

  /// The API has no profile page, so who is signed in comes from the token.
  static User _readUser(String accessToken) {
    final payload = base64Url.normalize(accessToken.split('.')[1]);
    final claims = jsonDecode(utf8.decode(base64Url.decode(payload))) as Map<String, dynamic>;
    return User(
      email: claims['email'] as String,
      role: UserRole.values.byName((claims['role'] as String).toLowerCase()),
    );
  }
}
