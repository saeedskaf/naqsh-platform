import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:naqsh/data/env/environment.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/models/response/notification_response.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kRequestTimeout = Duration(seconds: 10);

// ─────────────────────────────────────────────────────────────────────────────
// Notification Services
// ─────────────────────────────────────────────────────────────────────────────

class NotificationServices {
  // ───────────────────────────────────────────────────────────────────────────
  // Get Notifications
  // ───────────────────────────────────────────────────────────────────────────

  /// Get notifications with pagination and optional filters
  Future<NotificationResponse> getNotifications({
    int page = 1,
    String? status,
    String? search,
  }) async {
    final queryParams = {
      'page': page.toString(),
      if (status != null && status.isNotEmpty) 'status': status,
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final uri = Uri.parse(
      Environment.notificationsEndpoint,
    ).replace(queryParameters: queryParams);

    try {
      final response = await _authenticatedGet(uri);
      return NotificationResponse.fromJson(response);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to load notifications: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Mark Notifications as Read
  // ───────────────────────────────────────────────────────────────────────────

  /// Mark notifications as read
  ///
  /// - Pass specific IDs to mark only those notifications
  /// - Pass empty list or null to mark ALL notifications as read
  Future<bool> markNotificationsAsRead({List<int>? notificationIds}) async {
    final uri = Uri.parse(Environment.markNotificationsReadEndpoint);
    final idsToMark = notificationIds ?? [];

    _log(
      idsToMark.isEmpty
          ? '🔔 Marking ALL notifications as read'
          : '🔔 Marking ${idsToMark.length} notifications as read: $idsToMark',
    );

    try {
      await _authenticatedPost(uri, body: {'notification_ids': idsToMark});
      _log('✅ Notifications marked as read successfully');
      return true;
    } catch (e) {
      _log('⚠️ Failed to mark notifications as read: $e');
      return false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Get Unread Count
  // ───────────────────────────────────────────────────────────────────────────

  /// Get count of unread notifications
  Future<int> getUnreadCount() async {
    try {
      final response = await getNotifications(status: 'unread', page: 1);
      return response.count;
    } catch (e) {
      _log('Error getting unread count: $e');
      return 0;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Delete Notification
  // ───────────────────────────────────────────────────────────────────────────

  /// Delete a notification (if API supports it)
  Future<bool> deleteNotification(int notificationId) async {
    final uri = Uri.parse(
      '${Environment.notificationsEndpoint}$notificationId/',
    );

    try {
      await _authenticatedDelete(uri);
      _log('✅ Notification $notificationId deleted');
      return true;
    } catch (e) {
      _log('❌ Error deleting notification: $e');
      return false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HTTP Helpers
  // ───────────────────────────────────────────────────────────────────────────

  Future<String?> _getToken() async {
    final token = await secureStorage.readToken();
    if (token == null || token.isEmpty) {
      throw AuthException('No authentication token found');
    }
    return token;
  }

  Map<String, String> _buildHeaders(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> _authenticatedGet(Uri uri) async {
    final token = await _getToken();
    _log('GET $uri');

    final response = await http
        .get(uri, headers: _buildHeaders(token!))
        .timeout(
          _kRequestTimeout,
          onTimeout: () => throw TimeoutException('Request timeout'),
        );

    _logResponse(response);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>?> _authenticatedPost(
    Uri uri, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _getToken();
    _log('POST $uri');

    final response = await http
        .post(
          uri,
          headers: _buildHeaders(token!),
          body: body != null ? json.encode(body) : null,
        )
        .timeout(
          _kRequestTimeout,
          onTimeout: () => throw TimeoutException('Request timeout'),
        );

    _logResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body.isNotEmpty) {
        return json.decode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      }
      return null;
    }

    throw HttpException('Request failed: ${response.statusCode}');
  }

  Future<void> _authenticatedDelete(Uri uri) async {
    final token = await _getToken();
    _log('DELETE $uri');

    final response = await http
        .delete(uri, headers: _buildHeaders(token!))
        .timeout(
          _kRequestTimeout,
          onTimeout: () => throw TimeoutException('Request timeout'),
        );

    _logResponse(response);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw HttpException('Delete failed: ${response.statusCode}');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return json.decode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      case 401:
        throw AuthException('Unauthorized - please login again');
      case 404:
        throw NotFoundException('Resource not found');
      default:
        throw HttpException('Request failed: ${response.statusCode}');
    }
  }

  void _log(String message) {
    if (kDebugMode) {
      dev.log(message, name: 'NotificationServices');
    }
  }

  void _logResponse(http.Response response) {
    if (kDebugMode) {
      dev.log(
        'Response (${response.statusCode}): ${response.body}',
        name: 'NotificationServices',
      );
    }
  }

  String _extractMessage(Object error) {
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }
    return message;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Exceptions
// ─────────────────────────────────────────────────────────────────────────────

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);

  @override
  String toString() => message;
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}

// ─────────────────────────────────────────────────────────────────────────────
// Global Instance
// ─────────────────────────────────────────────────────────────────────────────

final notificationServices = NotificationServices();
