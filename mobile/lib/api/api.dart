import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

/// The live SASA API. Override at build time with
/// `--dart-define=SASA_API_URL=http://localhost:8020/api/v1`.
const String apiBaseUrl = String.fromEnvironment('SASA_API_URL', defaultValue: 'https://api.sasacompliance.com/api/v1');

/// A request that did not succeed, in words a person can act on.
class ApiError implements Exception {
  ApiError(this.message, {this.status = 0, this.code = 'request_failed', this.fieldErrors = const {}});

  final String message;
  final int status;
  final String code;
  final Map<String, List<String>> fieldErrors;

  bool get isOffline => code == 'offline';
  bool get isValidation => status == 422;

  /// The first message for each field, keyed by the field's top-level name.
  Map<String, String> get firstFieldErrors {
    final result = <String, String>{};
    fieldErrors.forEach((field, messages) {
      final key = field.split('.').first;
      if (!result.containsKey(key) && messages.isNotEmpty) result[key] = messages.first;
    });
    return result;
  }

  @override
  String toString() => message;
}

/// Holds the token and the chosen project for every request. The token lives
/// in the iOS Keychain / Android Keystore, never in plain storage.
class Api {
  Api._();
  static final Api instance = Api._();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'sasa.token';
  static const _deviceKey = 'sasa.device';

  String? _token;
  int? projectId;
  String _deviceId = 'mobile';
  void Function()? onUnauthenticated;
  final http.Client _client = http.Client();

  String? get token => _token;

  Future<String?> load() async {
    _token = await _storage.read(key: _tokenKey);
    var device = await _storage.read(key: _deviceKey);
    if (device == null) {
      device = '${Platform.operatingSystem}-${const Uuid().v4()}';
      await _storage.write(key: _deviceKey, value: device);
    }
    _deviceId = device;
    return _token;
  }

  Future<void> setToken(String? value) async {
    _token = value;
    if (value == null) {
      await _storage.delete(key: _tokenKey);
    } else {
      await _storage.write(key: _tokenKey, value: value);
    }
  }

  String get deviceName => 'SASA ${Platform.isIOS ? 'iPhone' : 'Android'} app (Flutter)';

  Uri _url(String path, Map<String, Object?>? query) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) params[key] = value.toString();
    });
    final uri = Uri.parse('$apiBaseUrl$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? query,
    Object? body,
    bool withoutProject = false,
    bool allowUnauthenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'X-Sasa-Device-Id': _deviceId,
      if (_token != null) 'Authorization': 'Bearer $_token',
      if (projectId != null && !withoutProject) 'X-Sasa-Project': '$projectId',
      if (body != null) 'Content-Type': 'application/json',
    };

    final request = http.Request(method, _url(path, query))..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request).timeout(const Duration(seconds: 30)));
    } on SocketException {
      throw ApiError('You are offline. Nothing was sent to SASA.', code: 'offline');
    } on TimeoutException {
      throw ApiError('SASA did not answer in time. Please try again.', code: 'unreachable');
    } on http.ClientException {
      throw ApiError('SASA could not be reached. Check your connection and try again.', code: 'unreachable');
    }

    if (response.statusCode == 204) return null;
    dynamic payload;
    if ((response.headers['content-type'] ?? '').contains('application/json')) {
      try {
        payload = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        payload = null;
      }
    }

    if (response.statusCode >= 400) {
      final map = payload is Map<String, dynamic> ? payload : const <String, dynamic>{};
      if (response.statusCode == 401 && !allowUnauthenticated) onUnauthenticated?.call();
      final errors = <String, List<String>>{};
      final raw = map['errors'];
      if (raw is Map) {
        raw.forEach((key, value) {
          if (value is List) errors['$key'] = value.map((item) => '$item').toList();
        });
      }
      throw ApiError(
        (map['message'] as String?) ?? 'Something went wrong. Please try again.',
        status: response.statusCode,
        code: (map['error'] as String?) ?? 'request_failed',
        fieldErrors: errors,
      );
    }
    return payload;
  }

  static String newUuid() => const Uuid().v4();
}
