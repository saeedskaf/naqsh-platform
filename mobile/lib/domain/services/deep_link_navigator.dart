import 'package:flutter/material.dart';
import 'package:naqsh/domain/services/posts_services.dart';
import 'package:naqsh/presentation/screens/posts/post_details_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kNavigationCooldown = Duration(milliseconds: 800);
const _kDuplicateKeyExpiry = Duration(seconds: 5);
const _kMaxRetries = 2;
const _kRetryDelay = Duration(milliseconds: 500);

// ─────────────────────────────────────────────────────────────────────────────
// Deep Link Navigator
// ─────────────────────────────────────────────────────────────────────────────

/// Navigator service for handling deep link navigation to posts
class DeepLinkNavigator {
  DeepLinkNavigator._();

  static final navigatorKey = GlobalKey<NavigatorState>();

  static bool _isNavigating = false;
  static String? _lastOpenedKey;
  static DateTime? _lastOpenedTime;

  // ───────────────────────────────────────────────────────────────────────────
  // Public API
  // ───────────────────────────────────────────────────────────────────────────

  /// Navigate to a post screen using either post ID or slug
  ///
  /// Set [showErrorSnackbar] to false if you want to handle errors yourself.
  /// The method will rethrow the error after hiding the loading dialog.
  static Future<void> navigateToPost({
    int? postId,
    String? postSlug,
    bool showErrorSnackbar = true,
  }) async {
    if (!_canNavigate(postId, postSlug)) return;

    final key = _buildKey(postId, postSlug);
    _isNavigating = true;
    _lastOpenedKey = key;
    _lastOpenedTime = DateTime.now();

    try {
      debugPrint('🚀 Navigating to post: postId=$postId, postSlug=$postSlug');

      _showLoadingDialog();

      // Fetch post with retry logic for network errors
      final post = await _fetchPostWithRetry(postId, postSlug);

      _hideLoadingDialog();

      debugPrint('✅ Post fetched: ${post.title}');

      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
      );
    } catch (e) {
      debugPrint('❌ Error navigating to post: $e');
      _hideLoadingDialog();

      if (showErrorSnackbar) {
        _showErrorSnackBar('تعذر فتح المنشور. الرجاء المحاولة مرة أخرى.');
      } else {
        // Rethrow for caller to handle
        rethrow;
      }
    } finally {
      Future.delayed(_kNavigationCooldown, () => _isNavigating = false);
    }
  }

  /// Fetch post with automatic retry for network errors
  static Future<dynamic> _fetchPostWithRetry(
    int? postId,
    String? postSlug,
  ) async {
    Exception? lastError;

    for (int attempt = 0; attempt <= _kMaxRetries; attempt++) {
      try {
        if (attempt > 0) {
          debugPrint('🔄 Retry attempt $attempt for post fetch');
          await Future.delayed(_kRetryDelay);
        }

        return postId != null
            ? await postsServices.getPostById(postId)
            : await postsServices.getPostBySlug(postSlug!);
      } catch (e) {
        lastError = e is Exception ? e : Exception(e.toString());

        // Only retry for network-related errors
        final errorStr = e.toString().toLowerCase();
        final isNetworkError =
            errorStr.contains('handshake') ||
            errorStr.contains('connection') ||
            errorStr.contains('socket') ||
            errorStr.contains('timeout') ||
            errorStr.contains('network');

        if (!isNetworkError || attempt == _kMaxRetries) {
          debugPrint('❌ Post fetch failed after ${attempt + 1} attempts: $e');
          throw lastError;
        }

        debugPrint('⚠️ Network error, will retry: $e');
      }
    }

    throw lastError ?? Exception('Unknown error fetching post');
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Validation
  // ───────────────────────────────────────────────────────────────────────────

  static bool _canNavigate(int? postId, String? postSlug) {
    // Validate input
    if (postId == null && postSlug == null) {
      debugPrint('⚠️ No post ID or slug provided');
      return false;
    }

    // Check if navigator is ready
    if (navigatorKey.currentState == null) {
      debugPrint('⚠️ Navigator not ready');
      return false;
    }

    // Prevent concurrent navigation
    if (_isNavigating) {
      debugPrint('⏭️ Navigation blocked (already navigating)');
      return false;
    }

    // Prevent rapid duplicate navigation (with expiry)
    final key = _buildKey(postId, postSlug);
    if (_isDuplicateNavigation(key)) {
      debugPrint('⏭️ Duplicate navigation blocked: $key');
      return false;
    }

    return true;
  }

  static String _buildKey(int? postId, String? postSlug) {
    return postId != null ? 'id:$postId' : 'slug:$postSlug';
  }

  static bool _isDuplicateNavigation(String key) {
    if (_lastOpenedKey != key) return false;
    if (_lastOpenedTime == null) return false;

    final elapsed = DateTime.now().difference(_lastOpenedTime!);
    return elapsed < _kDuplicateKeyExpiry;
  }

  // ───────────────────────────────────────────────────────────────────────────
  // UI Helpers
  // ───────────────────────────────────────────────────────────────────────────

  static void _showLoadingDialog() {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const _LoadingDialog(),
    );
  }

  static void _hideLoadingDialog() {
    final context = navigatorKey.currentContext;
    if (context != null && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  static void _showErrorSnackBar(String message) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading Dialog
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingDialog extends StatelessWidget {
  const _LoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: ColorsFrave.primaryColor),
              SizedBox(height: 16),
              Text(
                'جاري التحميل...',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
