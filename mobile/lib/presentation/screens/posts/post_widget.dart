import 'package:flutter/material.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/models/response/posts_response.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/screens/posts/post_details_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Post Widget
// ─────────────────────────────────────────────────────────────────────────────

class PostWidget extends StatefulWidget {
  final Post post;
  final VoidCallback? onTap;

  const PostWidget({super.key, required this.post, this.onTap});

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  bool _isLoggedIn = false;

  Post get _post => widget.post;
  bool get _showNewBadge => _isLoggedIn && !_post.isRead;
  bool get _showReadIndicator => _isLoggedIn && _post.isRead;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final token = await secureStorage.readToken();
    if (mounted) {
      setState(() => _isLoggedIn = token?.isNotEmpty ?? false);
    }
  }

  void _navigateToDetail() {
    widget.onTap?.call();
    Navigator.push(context, routeFrave(page: PostDetailScreen(post: _post)));
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _navigateToDetail,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: _cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ContentSection(post: _post, showNewBadge: _showNewBadge),
            if (_post.images.isNotEmpty) _ImageSection(post: _post),
            _FooterSection(post: _post, showReadIndicator: _showReadIndicator),
          ],
        ),
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: ColorsFrave.surfaceColor,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(
      color: ColorsFrave.primaryColor.withOpacity(.08),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: ColorsFrave.shadowDark.withOpacity(.08),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Content Section
// ─────────────────────────────────────────────────────────────────────────────

class _ContentSection extends StatelessWidget {
  final Post post;
  final bool showNewBadge;

  const _ContentSection({required this.post, required this.showNewBadge});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextCustom(
                  text: post.title,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.textPrimary,
                ),
              ),
              if (showNewBadge) ...[
                const SizedBox(width: 8),
                const _NewBadge(),
              ],
            ],
          ),
          const SizedBox(height: 8),
          TextCustom(
            text: post.shortDescription,
            fontSize: 14,
            color: ColorsFrave.textSecondary,
            maxLines: 2,
            textOverflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorsFrave.primaryColor,
            ColorsFrave.primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const TextCustom(
        text: 'جديد',
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image Section
// ─────────────────────────────────────────────────────────────────────────────

class _ImageSection extends StatelessWidget {
  final Post post;

  const _ImageSection({required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 280, minHeight: 120),
          decoration: BoxDecoration(
            color: ColorsFrave.primaryColor.withOpacity(.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              _buildImage(),
              if (post.images.length > 1)
                _ImageCountBadge(count: post.images.length),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Image.network(
      post.images[0].imageUrl.toString(),
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 160,
      color: ColorsFrave.primaryColor.withOpacity(.05),
      child: Center(
        child: Image.asset('assets/logo.png', fit: BoxFit.contain, height: 80),
      ),
    );
  }
}

class _ImageCountBadge extends StatelessWidget {
  final int count;

  const _ImageCountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 12,
      left: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(.65),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.image_outlined, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            TextCustom(
              text: '$count',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer Section
// ─────────────────────────────────────────────────────────────────────────────

class _FooterSection extends StatelessWidget {
  final Post post;
  final bool showReadIndicator;

  const _FooterSection({required this.post, required this.showReadIndicator});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          _TimeBadge(date: post.createdAt),
          const Spacer(),
          if (showReadIndicator)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: ColorsFrave.textSecondary.withOpacity(.6),
              ),
            ),
          const _ArrowButton(),
        ],
      ),
    );
  }
}

class _TimeBadge extends StatelessWidget {
  final DateTime date;

  const _TimeBadge({required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.access_time_rounded,
            size: 14,
            color: ColorsFrave.primaryColor,
          ),
          const SizedBox(width: 6),
          TextCustom(
            text: _formatDate(date),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ColorsFrave.primaryColor,
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 30) return 'منذ ${diff.inDays} يوم';
    return '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.arrow_forward_rounded,
        color: ColorsFrave.primaryColor,
        size: 18,
      ),
    );
  }
}
