import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:naqsh/data/env/environment.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/models/response/posts_response.dart';
import 'package:naqsh/domain/models/response/unread_count_response.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kRequestTimeout = Duration(seconds: 30);

// ─────────────────────────────────────────────────────────────────────────────
// Posts Services
// ─────────────────────────────────────────────────────────────────────────────

class PostsServices {
  // ───────────────────────────────────────────────────────────────────────────
  // Get Posts
  // ───────────────────────────────────────────────────────────────────────────

  Future<PostsResponse> getPosts({
    required int page,
    required int pageSize,
    required String type,
    String? region,
  }) async {
    final queryParams = {
      'page': page.toString(),
      'page_size': pageSize.toString(),
      'type': type,
      if (region != null) 'region': region,
    };

    final uri = Uri.parse(
      Environment.postsEndpoint,
    ).replace(queryParameters: queryParams);

    try {
      final response = await _get(uri, authenticated: true);
      return PostsResponse.fromJson(response);
    } catch (e) {
      throw Exception('Error fetching posts: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Get Unread Count
  // ───────────────────────────────────────────────────────────────────────────

  Future<UnreadCountResponse> getUnreadCount() async {
    final uri = Uri.parse(Environment.unreadCountEndpoint);

    try {
      final response = await _get(uri, authenticated: true);
      return UnreadCountResponse.fromJson(response);
    } catch (e) {
      throw Exception('Error fetching unread count: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Mark as Read
  // ───────────────────────────────────────────────────────────────────────────

  Future<bool> markAsRead(int postId) async {
    final uri = Uri.parse('${Environment.postsEndpoint}$postId/mark-read/');

    try {
      await _post(uri, authenticated: true);
      _log('✅ Post $postId marked as read');
      return true;
    } catch (e) {
      _log('⚠️ Failed to mark post $postId as read: $e');
      return false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Add Post
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> addPost({
    required String title,
    required String shortDescription,
    required String content,
    required String address,
    required String eventDate,
    required String category,
    required List<File> images,
    List<String>? youtubeUrls,
  }) async {
    final uri = Uri.parse(Environment.postsEndpoint);

    // Convert images to base64
    final encodedImages = await Future.wait(
      images.map((image) async {
        final bytes = await image.readAsBytes();
        return base64Encode(bytes);
      }),
    );

    final body = {
      'title': title,
      'short_description': shortDescription,
      'content': content,
      'address': address,
      'event_date': eventDate,
      'category': category,
      'images': encodedImages,
      'is_published': false,
      if (youtubeUrls != null && youtubeUrls.isNotEmpty)
        'youtube_urls': youtubeUrls,
    };

    try {
      await _post(uri, body: body, authenticated: true, expectedStatus: 201);
      _log('✅ Post added successfully');
    } catch (e) {
      throw Exception('Error adding post: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Get Post by ID
  // ───────────────────────────────────────────────────────────────────────────

  Future<Post> getPostById(int postId) async {
    final uri = Uri.parse('${Environment.postsEndpoint}$postId/');

    try {
      // Send token if logged in (for is_read status tracking)
      final response = await _get(uri, authenticated: true);
      return Post.fromJson(response);
    } catch (e) {
      throw Exception('Error fetching post: ${_extractMessage(e)}');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Get Post by Slug
  // ───────────────────────────────────────────────────────────────────────────

  Future<Post> getPostBySlug(String slug) async {
    final uri = Uri.parse('${Environment.postsEndpoint}slug/$slug/');

    try {
      // Send token if logged in (for is_read status tracking)
      final response = await _get(uri, authenticated: true);
      return Post.fromJson(response);
    } catch (e) {
      throw Exception('Error fetching post: ${_extractMessage(e)}');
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

    if (response.statusCode == expectedStatus) {
      if (response.body.isNotEmpty) {
        return json.decode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      }
      return null;
    }

    throw HttpException('Request failed with status ${response.statusCode}');
  }

  void _log(String message) {
    if (kDebugMode) {
      dev.log(message, name: 'PostsServices');
    }
  }

  void _logResponse(http.Response response) {
    if (kDebugMode) {
      dev.log(
        'Response (${response.statusCode}): ${response.body}',
        name: 'PostsServices',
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

final postsServices = PostsServices();
