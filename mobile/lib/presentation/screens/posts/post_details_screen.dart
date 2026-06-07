import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:naqsh/domain/models/response/posts_response.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/components/share_post_button.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';
import 'package:url_launcher/url_launcher.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Media Types
// ─────────────────────────────────────────────────────────────────────────────

enum MediaType { video, image }

class MediaItem {
  final MediaType type;
  final PostVideo? video;
  final PostImage? image;

  const MediaItem({required this.type, this.video, this.image});
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Detail Screen
// ─────────────────────────────────────────────────────────────────────────────

class PostDetailScreen extends StatefulWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late final PageController _pageController;
  late final List<MediaItem> _mediaItems;
  int _currentMediaIndex = 0;

  Post get _post => widget.post;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _mediaItems = _buildMediaItems();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<MediaItem> _buildMediaItems() {
    return [
      ..._post.videos.map((v) => MediaItem(type: MediaType.video, video: v)),
      ..._post.images.map((i) => MediaItem(type: MediaType.image, image: i)),
    ];
  }

  void _openImageViewer(int index) {
    final imageItems = _mediaItems
        .where((m) => m.type == MediaType.image)
        .toList();
    if (imageItems.isEmpty) return;

    final imageIndex =
        _mediaItems
            .take(index + 1)
            .where((m) => m.type == MediaType.image)
            .length -
        1;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: _FullScreenImageViewer(
            images: _post.images,
            initialIndex: imageIndex.clamp(0, _post.images.length - 1),
          ),
        ),
      ),
    );
  }

  Future<void> _openYoutubeVideo(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن فتح الفيديو'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsFrave.backgroundColor,
        appBar: _DetailAppBar(post: _post),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _MediaSlider(
              mediaItems: _mediaItems,
              pageController: _pageController,
              currentIndex: _currentMediaIndex,
              onPageChanged: (index) =>
                  setState(() => _currentMediaIndex = index),
              onImageTap: _openImageViewer,
              onVideoTap: _openYoutubeVideo,
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    text: _post.title,
                    color: ColorsFrave.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(height: 16),
                  _MetaInfo(post: _post),
                  const SizedBox(height: 24),
                  if (_post.shortDescription.isNotEmpty) ...[
                    _ShortDescriptionCard(text: _post.shortDescription),
                    const SizedBox(height: 24),
                  ],
                  if (_post.content.isNotEmpty)
                    _ContentCard(content: _post.content),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App Bar
// ─────────────────────────────────────────────────────────────────────────────

class _DetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Post post;

  const _DetailAppBar({required this.post});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorsFrave.surfaceColor,
              ColorsFrave.surfaceColor.withOpacity(0.95),
            ],
          ),
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ColorsFrave.primaryColor.withOpacity(.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: ColorsFrave.primaryColor.withOpacity(.12),
            ),
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 22,
            color: ColorsFrave.primaryColor,
          ),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: const TextCustom(
        text: 'تفاصيل المنشور',
        color: ColorsFrave.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => SharePostButton.showShareOptions(context, post),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Media Slider
// ─────────────────────────────────────────────────────────────────────────────

class _MediaSlider extends StatelessWidget {
  final List<MediaItem> mediaItems;
  final PageController pageController;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onImageTap;
  final ValueChanged<String> onVideoTap;

  const _MediaSlider({
    required this.mediaItems,
    required this.pageController,
    required this.currentIndex,
    required this.onPageChanged,
    required this.onImageTap,
    required this.onVideoTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final height = (screenWidth * 0.75).clamp(250.0, 500.0);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.05),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.shadowDark.withOpacity(.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          _buildPageView(),
          _buildGradientOverlay(),
          if (mediaItems.length > 1) ...[
            _MediaIndicators(items: mediaItems, currentIndex: currentIndex),
            _NavigationArrows(
              pageController: pageController,
              currentIndex: currentIndex,
              itemCount: mediaItems.length,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPageView() {
    if (mediaItems.isEmpty) {
      return Container(
        color: ColorsFrave.primaryColor.withOpacity(.05),
        child: Center(
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.contain,
            height: 120,
          ),
        ),
      );
    }

    return PageView.builder(
      controller: pageController,
      onPageChanged: onPageChanged,
      itemCount: mediaItems.length,
      itemBuilder: (_, index) {
        final item = mediaItems[index];
        if (item.type == MediaType.video) {
          return _VideoThumbnail(
            video: item.video!,
            onTap: () => onVideoTap(item.video!.youtubeUrl),
          );
        }
        return _ImageSlide(image: item.image!, onTap: () => onImageTap(index));
      },
    );
  }

  Widget _buildGradientOverlay() {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(.2),
              Colors.transparent,
              Colors.black.withOpacity(.15),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Video Thumbnail
// ─────────────────────────────────────────────────────────────────────────────

class _VideoThumbnail extends StatelessWidget {
  final PostVideo video;
  final VoidCallback onTap;

  const _VideoThumbnail({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            video.thumbnailUrl,
            fit: BoxFit.contain,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const Center(
                    child: CircularProgressIndicator(
                      color: ColorsFrave.primaryColor,
                    ),
                  ),
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          ),
          _buildPlayButton(),
          _buildVideoBadge(),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: ColorsFrave.primaryColor.withOpacity(.05),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            TextCustom(text: 'فيديو', fontSize: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 48,
        ),
      ),
    );
  }

  Widget _buildVideoBadge() {
    return Positioned(
      top: 16,
      left: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_outline, size: 16, color: Colors.white),
            SizedBox(width: 4),
            Text(
              'فيديو',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image Slide
// ─────────────────────────────────────────────────────────────────────────────

class _ImageSlide extends StatelessWidget {
  final PostImage image;
  final VoidCallback onTap;

  const _ImageSlide({required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            image.imageUrl.toString(),
            fit: BoxFit.contain,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const Center(
                    child: CircularProgressIndicator(
                      color: ColorsFrave.primaryColor,
                    ),
                  ),
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          ),
          _buildZoomHint(),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: ColorsFrave.primaryColor.withOpacity(.05),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', fit: BoxFit.contain, height: 80),
            const SizedBox(height: 12),
            const TextCustom(
              text: 'فشل تحميل الصورة',
              fontSize: 14,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomHint() {
    return Positioned(
      top: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.zoom_in_rounded, size: 16, color: Colors.white),
            SizedBox(width: 6),
            Text(
              'اضغط للتكبير',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Media Indicators
// ─────────────────────────────────────────────────────────────────────────────

class _MediaIndicators extends StatelessWidget {
  final List<MediaItem> items;
  final int currentIndex;

  const _MediaIndicators({required this.items, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 16,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(items.length, (index) {
          final isVideo = items[index].type == MediaType.video;
          final isActive = currentIndex == index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: isActive
                  ? (isVideo ? Colors.red : Colors.white)
                  : Colors.white.withOpacity(0.4),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: (isVideo ? Colors.red : Colors.white)
                            .withOpacity(0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Navigation Arrows
// ─────────────────────────────────────────────────────────────────────────────

class _NavigationArrows extends StatelessWidget {
  final PageController pageController;
  final int currentIndex;
  final int itemCount;

  const _NavigationArrows({
    required this.pageController,
    required this.currentIndex,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _ArrowButton(
          isRight: true,
          isEnabled: currentIndex > 0,
          onTap: () => pageController.previousPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          ),
        ),
        _ArrowButton(
          isRight: false,
          isEnabled: currentIndex < itemCount - 1,
          onTap: () => pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          ),
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final bool isRight;
  final bool isEnabled;
  final VoidCallback onTap;

  const _ArrowButton({
    required this.isRight,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: isRight ? 12 : null,
      left: isRight ? null : 12,
      top: 0,
      bottom: 0,
      child: Center(
        child: GestureDetector(
          onTap: isEnabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Icon(
              isRight
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: isEnabled ? Colors.white : Colors.white.withOpacity(0.3),
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Meta Info
// ─────────────────────────────────────────────────────────────────────────────

class _MetaInfo extends StatelessWidget {
  final Post post;

  const _MetaInfo({required this.post});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (post.address.isNotEmpty)
          _MetaBadge(
            icon: Icons.location_on_outlined,
            text: post.address,
            color: const Color(0xFF6B9FAE),
          ),
        _MetaBadge(
          icon: Icons.access_time_rounded,
          text: _formatDate(post.createdAt),
          color: ColorsFrave.primaryColor,
        ),
      ],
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

class _MetaBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MetaBadge({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(.2), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: TextCustom(
              text: text,
              color: ColorsFrave.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Short Description Card
// ─────────────────────────────────────────────────────────────────────────────

class _ShortDescriptionCard extends StatelessWidget {
  final String text;

  const _ShortDescriptionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorsFrave.primaryColor.withOpacity(.08),
            ColorsFrave.primaryColor.withOpacity(.03),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.15),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorsFrave.primaryColor.withOpacity(.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: ColorsFrave.primaryColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextCustom(
              text: text,
              color: ColorsFrave.primaryColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Content Card
// ─────────────────────────────────────────────────────────────────────────────

class _ContentCard extends StatelessWidget {
  final String content;

  const _ContentCard({required this.content});

  Future<void> _onOpenLink(LinkableElement link) async {
    String url;

    if (link is EmailElement) {
      // Extract clean email address (remove any existing mailto: prefix)
      final email = link.url
          .replaceFirst(RegExp(r'^mailto:', caseSensitive: false), '')
          .trim();
      url = 'mailto:$email';
    } else if (link is UrlElement) {
      url = link.url;
      // Ensure URL has a proper scheme
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }
    } else {
      url = link.url;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) {
      debugPrint('Invalid URL: $url');
      return;
    }

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Cannot launch URL: $url');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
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
      ),
      child: SelectableLinkify(
        text: content,
        onOpen: _onOpenLink,
        textAlign: TextAlign.justify,
        style: const TextStyle(
          fontSize: 16,
          height: 1.8,
          color: ColorsFrave.textPrimary,
        ),
        linkStyle: const TextStyle(
          fontSize: 16,
          height: 1.8,
          color: ColorsFrave.primaryColor,
          decoration: TextDecoration.underline,
          decorationColor: ColorsFrave.primaryColor,
        ),
        options: const LinkifyOptions(humanize: false, looseUrl: false),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full Screen Image Viewer
// ─────────────────────────────────────────────────────────────────────────────

class _FullScreenImageViewer extends StatefulWidget {
  final List<PostImage> images;
  final int initialIndex;

  const _FullScreenImageViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer> {
  late final PageController _pageController;
  late int _currentIndex;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          onTap: () => setState(() => _showControls = !_showControls),
          child: Stack(
            children: [
              _buildImageViewer(),
              _buildTopBar(),
              if (widget.images.length > 1) _buildBottomIndicators(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageViewer() {
    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) => setState(() => _currentIndex = index),
      itemCount: widget.images.length,
      itemBuilder: (_, index) {
        return InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Center(
            child: Image.network(
              widget.images[index].imageUrl.toString(),
              fit: BoxFit.contain,
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: ColorsFrave.primaryColor,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'جاري التحميل...',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                );
              },
              errorBuilder: (_, __, ___) => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      size: 64,
                      color: Colors.white54,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'فشل تحميل الصورة',
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 8,
            bottom: 16,
            left: 16,
            right: 16,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.7), Colors.transparent],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCloseButton(),
              if (widget.images.length > 1) _buildPageCounter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCloseButton() {
    return IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
      ),
      onPressed: () => Navigator.pop(context),
    );
  }

  Widget _buildPageCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        '${_currentIndex + 1} / ${widget.images.length}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBottomIndicators() {
    return Positioned(
      bottom: 32,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withOpacity(0.6), Colors.transparent],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.images.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentIndex == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _currentIndex == index
                      ? Colors.white
                      : Colors.white.withOpacity(0.4),
                  boxShadow: _currentIndex == index
                      ? [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
