import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/api.dart';
import '../api/models.dart';

enum Appearance { system, dark, light }

/// Who is signed in, which project they are working on, and what they may do.
/// The API re-checks every permission on every request; this only decides
/// what the app shows.
class Session extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _userKey = 'sasa.user';
  static const _projectKey = 'sasa.project';
  static const _appearanceKey = 'sasa.appearance';

  bool restoring = true;
  CurrentUser? user;
  Membership? project;
  Appearance appearance = Appearance.dark;

  /// Bumped whenever the data on screen must be reloaded (a save, a project switch).
  int revision = 0;

  List<Membership> get projects => user?.projects ?? const [];

  bool can(String permission) => (user?.isSystemAdmin ?? false) || (project?.permissions.contains(permission) ?? false);

  Future<void> restore() async {
    Api.instance.onUnauthenticated = () => _clearLocal();
    final stored = await _storage.read(key: _appearanceKey);
    appearance = Appearance.values.firstWhere((a) => a.name == stored, orElse: () => Appearance.dark);

    final token = await Api.instance.load();
    if (token == null) {
      restoring = false;
      notifyListeners();
      return;
    }
    final preferred = int.tryParse(await _storage.read(key: _projectKey) ?? '');
    final cached = await _storage.read(key: _userKey);
    if (cached != null) {
      try {
        await _apply(CurrentUser(jsonDecode(cached) as Json), preferred);
      } catch (_) {}
    }
    restoring = false;
    notifyListeners();

    try {
      final fresh = await Api.instance.request('/auth/me', withoutProject: true);
      await _apply(CurrentUser((fresh as Json)['data'] as Json), preferred);
    } catch (_) {
      // Offline with a cached profile: carry on. A rejected token has
      // already cleared the session through the 401 handler.
    }
  }

  Future<void> _apply(CurrentUser next, int? preferred) async {
    final list = next.projects;
    Membership? chosen;
    for (final candidate in list) {
      if (candidate.id == preferred) chosen = candidate;
    }
    chosen ??= list.where((p) => p.isDefault).firstOrNull ?? list.firstOrNull;
    Api.instance.projectId = chosen?.id;
    if (chosen != null) await _storage.write(key: _projectKey, value: '${chosen.id}');
    await _storage.write(key: _userKey, value: jsonEncode(next.json));
    user = next;
    project = chosen;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final response = await Api.instance.request(
      '/auth/login',
      method: 'POST',
      withoutProject: true,
      allowUnauthenticated: true,
      body: {'email': email.trim(), 'password': password, 'device_name': Api.instance.deviceName},
    );
    final data = (response as Json)['data'] as Json;
    await Api.instance.setToken(data['token'] as String);
    revision++;
    await _apply(CurrentUser(data['user'] as Json), null);
  }

  Future<void> signOut() async {
    try {
      await Api.instance.request('/auth/logout', method: 'POST', withoutProject: true, allowUnauthenticated: true);
    } catch (_) {
      // Signing out on the phone must work with no connection.
    }
    await _clearLocal();
  }

  Future<void> _clearLocal() async {
    await Api.instance.setToken(null);
    Api.instance.projectId = null;
    await _storage.delete(key: _userKey);
    user = null;
    project = null;
    revision++;
    notifyListeners();
  }

  Future<void> switchProject(int id) async {
    if (user == null) return;
    revision++;
    await _apply(user!, id);
  }

  Future<void> setAppearance(Appearance value) async {
    appearance = value;
    await _storage.write(key: _appearanceKey, value: value.name);
    notifyListeners();
  }

  /// Tells every screen to reload, after something was saved.
  void changed() {
    revision++;
    notifyListeners();
  }
}
