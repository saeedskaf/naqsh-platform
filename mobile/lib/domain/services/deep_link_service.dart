import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:app_links/app_links.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Deep Link Service
// ─────────────────────────────────────────────────────────────────────────────

/// Service to handle deep links in the app
///
/// Supports both app scheme (naqsh://) and web links (https://naqshalibtikar.com)
///
/// Usage:
/// ```dart
/// deepLinkService.onLinkReceived = (uri) {
///   final postId = DeepLinkService.getPostIdFromLink(uri);
///   // handle navigation
/// };
/// await deepLinkService.initialize();
/// ```
class DeepLinkService {
  DeepLinkService._internal();

  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _subscription;

  /// Callback to handle incoming deep links
  Function(Uri)? onLinkReceived;

  // ───────────────────────────────────────────────────────────────────────────
  // Lifecycle
  // ───────────────────────────────────────────────────────────────────────────

  /// Initialize deep linking - call in main.dart after app starts
  Future<void> initialize() async {
    _appLinks = AppLinks();

    try {
      await _handleInitialLink();
      _listenToLinks();
    } catch (e) {
      debugPrint('⚠️ Failed to initialize deep linking: $e');
    }
  }

  /// Dispose the service
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Link Handling
  // ───────────────────────────────────────────────────────────────────────────

  /// Handle initial link (cold start)
  Future<void> _handleInitialLink() async {
    final initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      debugPrint('🔗 App opened with link: $initialLink');
      _processLink(initialLink);
    }
  }

  /// Listen for links while app is running (warm start)
  void _listenToLinks() {
    _subscription = _appLinks.uriLinkStream.listen((Uri link) {
      debugPrint('🔗 Received link: $link');
      _processLink(link);
    }, onError: (error) => debugPrint('⚠️ Deep link error: $error'));
  }

  /// Process incoming deep link
  void _processLink(Uri uri) {
    if (onLinkReceived != null) {
      onLinkReceived!(uri);
    } else {
      debugPrint('⚠️ No link handler registered');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Static Parsers
  // ───────────────────────────────────────────────────────────────────────────

  /// Extract post ID from deep link
  ///
  /// Supports formats:
  /// - naqsh://post/{id}
  /// - https://naqshalibtikar.com/post/{id}
  ///
  /// Returns null if the path contains a slug instead of an ID
  static int? getPostIdFromLink(Uri uri) {
    final idOrSlug = _extractPostIdentifier(uri);
    if (idOrSlug == null) return null;

    final postId = int.tryParse(idOrSlug);
    if (postId != null) return postId;

    return null;
  }

  /// Extract post slug from deep link
  ///
  /// Supports formats:
  /// - naqsh://post/{slug}
  /// - https://naqshalibtikar.com/post/{slug}
  ///
  /// Returns null if the path contains an ID instead of a slug
  static String? getPostSlugFromLink(Uri uri) {
    final idOrSlug = _extractPostIdentifier(uri);
    if (idOrSlug == null) return null;

    // If it parses as int, it's an ID not a slug
    if (int.tryParse(idOrSlug) != null) return null;

    return idOrSlug;
  }

  /// Extract the post identifier (ID or slug) from URI path
  static String? _extractPostIdentifier(Uri uri) {
    try {
      final segments = uri.pathSegments;

      // Expect format: /post/{identifier}
      if (segments.length >= 2 && segments[0] == 'post') {
        return segments[1];
      }
    } catch (e) {
      debugPrint('⚠️ Error parsing link: $e');
    }
    return null;
  }
}

/// Global instance of the deep link service
final deepLinkService = DeepLinkService();
