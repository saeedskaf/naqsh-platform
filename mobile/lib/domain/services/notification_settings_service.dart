import 'dart:convert';
import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:naqsh/data/env/environment.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kRequestTimeout = Duration(seconds: 30);

// ─────────────────────────────────────────────────────────────────────────────
// Notification Settings Services
// ─────────────────────────────────────────────────────────────────────────────

class NotificationSettingsServices {
  // ───────────────────────────────────────────────────────────────────────────
  // Get Settings
  // ───────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getSettings() async {
    final uri = Uri.parse(Environment.notificationSettingsEndpoint);

    try {
      final response = await _get(uri);
      _log('✅ GET Notification Settings Response:');
      _logJson(response);
      return response;
    } catch (e) {
      throw Exception(
        'Error fetching notification settings: ${_extractMessage(e)}',
      );
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Update Settings (PUT)
  // ───────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> updateSettings(
    List<String> enabledCategories,
  ) async {
    final uri = Uri.parse(Environment.notificationSettingsEndpoint);

    final body = {'enabled_categories': enabledCategories};

    _log('📤 PUT Request: $body');

    try {
      final response = await _put(uri, body: body);
      _log('✅ PUT Response:');
      _logJson(response);
      return response;
    } catch (e) {
      throw Exception('Error updating settings: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Patch Settings (PATCH)
  // ───────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> patchSettings(
    List<String> enabledCategories,
  ) async {
    final uri = Uri.parse(Environment.notificationSettingsEndpoint);

    final body = {'enabled_categories': enabledCategories};

    _log('📤 PATCH Request: $body');

    try {
      final response = await _patch(uri, body: body);
      _log('✅ PATCH Response:');
      _logJson(response);
      return response;
    } catch (e) {
      throw Exception('Error patching settings: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HTTP Methods
  // ───────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final token = await secureStorage.readToken();

    _log('🌐 GET: $uri');

    final response = await http
        .get(uri, headers: _headers(token))
        .timeout(_kRequestTimeout);

    return _handleResponse(response, 'GET');
  }

  Future<Map<String, dynamic>> _put(
    Uri uri, {
    required Map<String, dynamic> body,
  }) async {
    final token = await secureStorage.readToken();

    _log('🌐 PUT: $uri');

    final response = await http
        .put(uri, headers: _headers(token), body: jsonEncode(body))
        .timeout(_kRequestTimeout);

    return _handleResponse(response, 'PUT');
  }

  Future<Map<String, dynamic>> _patch(
    Uri uri, {
    required Map<String, dynamic> body,
  }) async {
    final token = await secureStorage.readToken();

    _log('🌐 PATCH: $uri');

    final response = await http
        .patch(uri, headers: _headers(token), body: jsonEncode(body))
        .timeout(_kRequestTimeout);

    return _handleResponse(response, 'PATCH');
  }

  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Map<String, dynamic> _handleResponse(http.Response response, String method) {
    final body = utf8.decode(response.bodyBytes);

    _log('📥 $method Status: ${response.statusCode}');
    _log('📥 $method Body: $body');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body.isEmpty) return {};
      return jsonDecode(body) as Map<String, dynamic>;
    }

    throw Exception('$method failed [${response.statusCode}]: $body');
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Helpers
  // ───────────────────────────────────────────────────────────────────────────

  void _log(String message) {
    if (kDebugMode) {
      dev.log(message, name: 'NotificationSettings');
      debugPrint('[NotificationSettings] $message');
    }
  }

  void _logJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      final formatted = const JsonEncoder.withIndent('  ').convert(json);
      dev.log(formatted, name: 'NotificationSettings');
      debugPrint('[NotificationSettings] $formatted');
    }
  }

  String _extractMessage(Object error) {
    final message = error.toString();
    return message.startsWith('Exception: ') ? message.substring(11) : message;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Singleton
// ─────────────────────────────────────────────────────────────────────────────

final notificationSettingsServices = NotificationSettingsServices();
