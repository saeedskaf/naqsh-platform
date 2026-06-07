import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:naqsh/data/env/environment.dart';
import 'package:naqsh/domain/models/response/advertisements_response.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kRequestTimeout = Duration(seconds: 30);

// ─────────────────────────────────────────────────────────────────────────────
// Advertisements Services
// ─────────────────────────────────────────────────────────────────────────────

class AdvertisementsServices {
  Future<List<Advertisement>> fetchAds() async {
    final uri = Uri.parse(Environment.advertisementEndpoint);

    _log('GET $uri');

    try {
      final response = await http
          .get(uri, headers: _defaultHeaders)
          .timeout(_kRequestTimeout);

      _logResponse(response);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data
            .map((e) => Advertisement.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw HttpException(
        'Failed to load advertisements: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Error fetching advertisements: ${_extractMessage(e)}');
    }
  }

  Map<String, String> get _defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  void _log(String message) {
    if (kDebugMode) {
      dev.log(message, name: 'AdvertisementsServices');
    }
  }

  void _logResponse(http.Response response) {
    if (kDebugMode) {
      dev.log(
        'Response (${response.statusCode}): ${response.body}',
        name: 'AdvertisementsServices',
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

final advertisementsServices = AdvertisementsServices();
