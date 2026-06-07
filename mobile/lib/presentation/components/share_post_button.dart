import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:naqsh/domain/models/response/posts_response.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

/// Utility class for sharing posts through various channels
class SharePostButton {
  // Private constructor to prevent instantiation
  SharePostButton._();

  /// Generates a deep link for the post (for app navigation)
  static String generatePostLink(Post post) => 'naqsh://post/${post.id}';

  /// Generates a web link for the post (for sharing)
  static String generateWebLink(Post post) =>
      'https://naqshalibtikar.com/post/${post.id}';

  /// Share post using the native share dialog
  static Future<void> sharePost(BuildContext context, Post post) async {
    if (!context.mounted) return;

    final webLink = generateWebLink(post);
    final text = '${post.title}\n\n$webLink';

    try {
      final box = context.findRenderObject() as RenderBox?;
      final sharePositionOrigin = box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null;

      await Share.share(
        text,
        subject: post.title,
        sharePositionOrigin: sharePositionOrigin,
      );
    } catch (e) {
      debugPrint('Error sharing post: $e');
      if (context.mounted) {
        _showSnackBar(context, 'فشلت عملية المشاركة');
      }
    }
  }

  /// Share post directly to WhatsApp
  static Future<void> shareToWhatsApp(BuildContext context, Post post) async {
    if (!context.mounted) return;

    final webLink = generateWebLink(post);
    final message = Uri.encodeComponent('${post.title}\n\n$webLink');
    final uri = Uri.parse('whatsapp://send?text=$message');

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to general share if WhatsApp is not available
        if (context.mounted) {
          await sharePost(context, post);
        }
      }
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
      if (context.mounted) {
        await sharePost(context, post);
      }
    }
  }

  /// Copy post link to clipboard
  static Future<void> copyLink(BuildContext context, Post post) async {
    if (!context.mounted) return;

    final link = generateWebLink(post);
    try {
      await Clipboard.setData(ClipboardData(text: link));
      if (context.mounted) {
        _showSnackBar(context, 'تم نسخ الرابط');
      }
    } catch (e) {
      debugPrint('Error copying link: $e');
      if (context.mounted) {
        _showSnackBar(context, 'فشل نسخ الرابط');
      }
    }
  }

  /// Show bottom sheet with share options
  static void showShareOptions(BuildContext context, Post post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: BoxDecoration(
            color: ColorsFrave.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  'مشاركة المنشور',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColorsFrave.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),

                // Share option
                _buildShareOption(
                  ctx,
                  icon: Icons.share_rounded,
                  iconColor: ColorsFrave.primaryColor,
                  title: 'مشاركة',
                  subtitle: 'مشاركة المنشور عبر التطبيقات',
                  onTap: () {
                    Navigator.pop(ctx);
                    sharePost(context, post);
                  },
                ),
                const SizedBox(height: 12),

                // WhatsApp option
                _buildShareOption(
                  ctx,
                  icon: Icons.message_rounded,
                  iconColor: const Color(0xFF25D366),
                  title: 'واتساب',
                  subtitle: 'مشاركة المنشور عبر واتساب',
                  onTap: () {
                    Navigator.pop(ctx);
                    shareToWhatsApp(context, post);
                  },
                ),
                const SizedBox(height: 12),

                // Copy link option
                _buildShareOption(
                  ctx,
                  icon: Icons.link_rounded,
                  iconColor: const Color(0xFF6B9FAE),
                  title: 'نسخ الرابط',
                  subtitle: 'نسخ رابط المنشور',
                  onTap: () {
                    Navigator.pop(ctx);
                    copyLink(context, post);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build a single share option widget
  static Widget _buildShareOption(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: iconColor.withOpacity(0.15), width: 1.5),
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),

            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: ColorsFrave.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow icon
            Icon(
              Icons.arrow_back_ios_rounded,
              size: 16,
              color: ColorsFrave.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  /// Show a snackbar message
  static void _showSnackBar(BuildContext context, String message) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
        backgroundColor: ColorsFrave.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
