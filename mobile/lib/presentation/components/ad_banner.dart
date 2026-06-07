import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:naqsh/domain/models/response/advertisements_response.dart';
import 'package:naqsh/domain/services/deep_link_navigator.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kScrollTick = Duration(milliseconds: 20);
const _kDefaultSpeed = 0.8;
const _kBannerHeight = 50.0;
const _kPauseDuration = Duration(seconds: 3);

// ─────────────────────────────────────────────────────────────────────────────
// Ad Banner
// ─────────────────────────────────────────────────────────────────────────────

class AdBanner extends StatefulWidget {
  final List<Advertisement> items;
  final double height;
  final double speed;

  const AdBanner({
    super.key,
    required this.items,
    this.height = _kBannerHeight,
    this.speed = _kDefaultSpeed,
  });

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  late final ScrollController _scrollController;
  Timer? _scrollTimer;
  bool _isPaused = false;

  List<Advertisement> get _loopedItems => [
    ...widget.items,
    ...widget.items,
    ...widget.items,
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _startScroll();
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startScroll() {
    _scrollTimer = Timer.periodic(_kScrollTick, (_) {
      if (_isPaused || !_scrollController.hasClients) return;

      final max = _scrollController.position.maxScrollExtent;
      final next = _scrollController.offset + widget.speed;
      _scrollController.jumpTo(next >= max ? 0 : next);
    });
  }

  void _onAdTap(Advertisement ad) {
    if (ad.postId == null) return;

    HapticFeedback.lightImpact();

    // Pause scrolling briefly so user sees the tap
    _isPaused = true;
    Future.delayed(_kPauseDuration, () {
      if (mounted) _isPaused = false;
    });

    // Navigate to the linked post
    DeepLinkNavigator.navigateToPost(postId: ad.postId);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          const _AdIcon(),
          Expanded(child: _buildScrollingList()),
        ],
      ),
    );
  }

  Widget _buildScrollingList() {
    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _loopedItems.length,
      itemBuilder: (_, index) {
        final ad = _loopedItems[index];
        return _AdItem(
          text: ad.text,
          hasLink: ad.postId != null,
          onTap: () => _onAdTap(ad),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ad Icon
// ─────────────────────────────────────────────────────────────────────────────

class _AdIcon extends StatelessWidget {
  const _AdIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.08),
        border: Border(
          left: BorderSide(color: ColorsFrave.primaryColor.withOpacity(.12)),
        ),
      ),
      child: const Icon(
        Icons.campaign_rounded,
        color: ColorsFrave.primaryColor,
        size: 20,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ad Item
// ─────────────────────────────────────────────────────────────────────────────

class _AdItem extends StatelessWidget {
  final String text;
  final bool hasLink;
  final VoidCallback onTap;

  const _AdItem({
    required this.text,
    required this.hasLink,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hasLink ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: ColorsFrave.primaryColor.withOpacity(.4),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            TextCustom(
              text: text,
              color: ColorsFrave.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ],
        ),
      ),
    );
  }
}
