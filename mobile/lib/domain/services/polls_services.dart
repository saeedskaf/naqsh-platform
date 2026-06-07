import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:naqsh/data/env/environment.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/models/response/polls_response.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kRequestTimeout = Duration(seconds: 30);

// ─────────────────────────────────────────────────────────────────────────────
// Polls Services
// ─────────────────────────────────────────────────────────────────────────────

class PollsServices {
  // ───────────────────────────────────────────────────────────────────────────
  // Get Polls
  // ───────────────────────────────────────────────────────────────────────────

  /// Get polls with pagination and optional filters
  Future<PollsResponse> getPolls({
    int page = 1,
    int pageSize = 10,
    String? search,
    String? ordering,
  }) async {
    final queryParams = {
      'page': page.toString(),
      'page_size': pageSize.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (ordering != null && ordering.isNotEmpty) 'ordering': ordering,
    };

    final uri = Uri.parse(
      Environment.pollsEndpoint,
    ).replace(queryParameters: queryParams);

    try {
      final response = await _get(uri, authenticated: true);
      return PollsResponse.fromJson(response);
    } catch (e) {
      throw Exception('Error fetching polls: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Get Single Poll
  // ───────────────────────────────────────────────────────────────────────────

  /// Get a single poll by ID
  Future<Poll> getPollById(int pollId) async {
    final uri = Uri.parse('${Environment.pollsEndpoint}$pollId/');

    try {
      final response = await _get(uri, authenticated: true);
      return Poll.fromJson(response);
    } catch (e) {
      throw Exception('Error fetching poll: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Vote in Poll
  // ───────────────────────────────────────────────────────────────────────────

  /// Vote in a poll
  ///
  /// Returns the updated Poll with new vote counts
  /// Throws exception if:
  /// - User already voted (unless multiple choices allowed)
  /// - Poll is closed or expired
  Future<Poll> vote({required int pollId, required int choiceId}) async {
    final uri = Uri.parse('${Environment.pollsEndpoint}$pollId/vote/');

    _log('🗳️ Voting in poll $pollId with choice $choiceId');

    try {
      final response = await _post(
        uri,
        body: {'choice_id': choiceId},
        authenticated: true,
        expectedStatus: 201,
      );

      _log('✅ Vote submitted successfully');
      return Poll.fromJson(response!);
    } on VoteException {
      rethrow;
    } catch (e) {
      throw Exception('Error submitting vote: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HTTP Helpers
  // ───────────────────────────────────────────────────────────────────────────

  Future<Map<String, String>> _buildHeaders({
    bool authenticated = false,
  }) async {
    final headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = await secureStorage.readToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<Map<String, dynamic>> _get(
    Uri uri, {
    bool authenticated = false,
  }) async {
    _log('GET $uri');

    final headers = await _buildHeaders(authenticated: authenticated);
    final response = await http
        .get(uri, headers: headers)
        .timeout(_kRequestTimeout);

    _logResponse(response);

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }

    throw HttpException('Request failed with status ${response.statusCode}');
  }

  Future<Map<String, dynamic>?> _post(
    Uri uri, {
    Map<String, dynamic>? body,
    bool authenticated = false,
    int expectedStatus = 200,
  }) async {
    _log('POST $uri');

    final headers = await _buildHeaders(authenticated: authenticated);
    final response = await http
        .post(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(_kRequestTimeout);

    _logResponse(response);

    if (response.statusCode == expectedStatus || response.statusCode == 200) {
      if (response.body.isNotEmpty) {
        return json.decode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      }
      return null;
    }

    // Handle specific vote errors
    if (response.statusCode == 400) {
      final errorBody = json.decode(utf8.decode(response.bodyBytes));
      final errorMessage = _extractErrorMessage(errorBody);
      throw VoteException(errorMessage);
    }

    if (response.statusCode == 401) {
      throw AuthException('يرجى تسجيل الدخول للتصويت');
    }

    throw HttpException('Request failed with status ${response.statusCode}');
  }

  String _extractErrorMessage(dynamic errorBody) {
    if (errorBody is Map) {
      // Try common error field names
      if (errorBody.containsKey('detail'))
        return errorBody['detail'].toString();
      if (errorBody.containsKey('error')) return errorBody['error'].toString();
      if (errorBody.containsKey('message'))
        return errorBody['message'].toString();
      if (errorBody.containsKey('non_field_errors')) {
        final errors = errorBody['non_field_errors'];
        if (errors is List && errors.isNotEmpty) return errors.first.toString();
      }
    }
    return 'حدث خطأ أثناء التصويت';
  }

  void _log(String message) {
    if (kDebugMode) {
      dev.log(message, name: 'PollsServices');
    }
  }

  void _logResponse(http.Response response) {
    if (kDebugMode) {
      dev.log(
        'Response (${response.statusCode}): ${response.body}',
        name: 'PollsServices',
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

class VoteException implements Exception {
  final String message;
  VoteException(this.message);

  @override
  String toString() => message;
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

// ─────────────────────────────────────────────────────────────────────────────
// Global Instance
// ─────────────────────────────────────────────────────────────────────────────

final pollsServices = PollsServices();
