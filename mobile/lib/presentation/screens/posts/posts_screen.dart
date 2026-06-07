import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/domain/bloc/advertisements/advertisements_bloc.dart';
import 'package:naqsh/domain/bloc/posts/posts_bloc.dart';
import 'package:naqsh/presentation/components/ad_banner.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/screens/posts/empty_widget.dart';
import 'package:naqsh/presentation/screens/posts/error_widget.dart';
import 'package:naqsh/presentation/screens/posts/loading_widgets.dart';
import 'package:naqsh/presentation/screens/posts/post_widget.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants & Data
// ─────────────────────────────────────────────────────────────────────────────

const _kScrollThreshold = 200.0;
const _kDebounceDelay = Duration(milliseconds: 200);
const _kLoadingCooldown = Duration(seconds: 1);

const _regions = [
  "الكل",
  "الوسطى",
  "الشرقية",
  "الغربية",
  "الجنوبية",
  "الشمالية",
];

const _regionMapping = {
  "الوسطى": "central",
  "الشرقية": "eastern",
  "الغربية": "western",
  "الجنوبية": "southern",
  "الشمالية": "northern",
};

class _CategoryInfo {
  final String title;
  final IconData icon;
  final Color color;

  const _CategoryInfo(this.title, this.icon, this.color);
}

const _categoryInfoMap = {
  'jobs': _CategoryInfo(
    'الوظائف',
    Icons.work_outline_rounded,
    Color(0xFF5B7C99),
  ),
  'training': _CategoryInfo(
    'التدريب والتأهيل',
    Icons.school_outlined,
    Color(0xFFB47EB3),
  ),
  'activities': _CategoryInfo(
    'الفعاليات والأنشطة',
    Icons.celebration_outlined,
    Color(0xFFE8956F),
  ),
  'articles': _CategoryInfo(
    'المقابلات والمقالات',
    Icons.article_outlined,
    Color(0xFF6B9FAE),
  ),
  'volunteer': _CategoryInfo(
    'التطوع',
    Icons.volunteer_activism_outlined,
    Color(0xFF8FB996),
  ),
  'ads': _CategoryInfo('الإعلانات', Icons.campaign_outlined, Color(0xFFD4879C)),
};

// ─────────────────────────────────────────────────────────────────────────────
// Posts Screen
// ─────────────────────────────────────────────────────────────────────────────

class PostsScreen extends StatefulWidget {
  final String type;

  const PostsScreen({super.key, required this.type});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final _scrollController = ScrollController();
  Timer? _debounce;

  bool _isLoadingMore = false;
  String? _selectedRegion;

  _CategoryInfo get _categoryInfo =>
      _categoryInfoMap[widget.type] ??
      const _CategoryInfo(
        'المنشورات',
        Icons.category_outlined,
        ColorsFrave.primaryColor,
      );

  Color get _categoryColor => _categoryInfo.color;
  bool get _isJobsCategory => widget.type == 'jobs';

  @override
  void initState() {
    super.initState();
    if (_isJobsCategory) _selectedRegion = "الكل";

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPosts());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _loadPosts({int? page}) {
    context.read<PostsBloc>().add(
      OnGetPostsEvent(
        page,
        page == null ? null : 10,
        widget.type,
        region: _getRegionParam(),
      ),
    );
  }

  String? _getRegionParam() {
    if (!_isJobsCategory ||
        _selectedRegion == null ||
        _selectedRegion == "الكل") {
      return null;
    }
    return _regionMapping[_selectedRegion];
  }

  Future<void> _refresh() async {
    _isLoadingMore = false;
    _loadPosts();
    context.read<PostsBloc>().add(OnRefreshUnreadCountEvent());
  }

  void _onScroll() {
    _debounce?.cancel();
    _debounce = Timer(_kDebounceDelay, () {
      // Check if widget is still mounted and controller is attached
      if (!mounted || !_scrollController.hasClients) return;

      final state = context.read<PostsBloc>().state;
      final position = _scrollController.position;

      if (position.pixels >= position.maxScrollExtent - _kScrollThreshold) {
        if (state is PostsLoaded && !state.hasReachedMax && !_isLoadingMore) {
          _isLoadingMore = true;
          _loadPosts(page: state.currentPage + 1);

          Future.delayed(_kLoadingCooldown, () {
            if (mounted) setState(() => _isLoadingMore = false);
          });
        }
      }
    });
  }

  void _onPostTapped(int postId, bool isRead) {
    if (!isRead) {
      context.read<PostsBloc>().add(OnMarkPostAsReadEvent(postId));
    }
  }

  void _onBackPressed() {
    Navigator.pop(context);
    context.read<PostsBloc>().add(OnRefreshUnreadCountEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsFrave.backgroundColor,
        appBar: _PostsAppBar(
          categoryInfo: _categoryInfo,
          onBack: _onBackPressed,
          onRefresh: _refresh,
        ),
        body: Column(
          children: [
            const _AdBannerSection(),
            if (_isJobsCategory)
              _RegionFilter(
                selectedRegion: _selectedRegion,
                categoryColor: _categoryColor,
                onChanged: (region) {
                  setState(() => _selectedRegion = region);
                  _refresh();
                },
              ),
            Expanded(
              child: RefreshIndicator(
                color: _categoryColor,
                onRefresh: _refresh,
                child: _PostsListView(
                  scrollController: _scrollController,
                  categoryColor: _categoryColor,
                  onPostTapped: _onPostTapped,
                  onRetry: _refresh,
                ),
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

class _PostsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final _CategoryInfo categoryInfo;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  const _PostsAppBar({
    required this.categoryInfo,
    required this.onBack,
    required this.onRefresh,
  });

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
      centerTitle: true,
      leading: _AppBarButton(
        icon: Icons.arrow_back_rounded,
        color: categoryInfo.color,
        onPressed: onBack,
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CategoryIcon(icon: categoryInfo.icon, color: categoryInfo.color),
          const SizedBox(width: 12),
          TextCustom(
            text: categoryInfo.title,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: ColorsFrave.textPrimary,
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: _AppBarButton(
            icon: Icons.refresh_rounded,
            color: categoryInfo.color,
            onPressed: onRefresh,
          ),
        ),
      ],
    );
  }
}

class _AppBarButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _AppBarButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(.12)),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
      onPressed: onPressed,
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _CategoryIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(.2)),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ad Banner Section
// ─────────────────────────────────────────────────────────────────────────────

class _AdBannerSection extends StatelessWidget {
  const _AdBannerSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdvertisementsBloc, AdvertisementsState>(
      builder: (context, state) {
        if (state is! AdvertisementsLoaded || state.advertisements.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: AdBanner(items: state.advertisements),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Region Filter
// ─────────────────────────────────────────────────────────────────────────────

class _RegionFilter extends StatelessWidget {
  final String? selectedRegion;
  final Color categoryColor;
  final ValueChanged<String?> onChanged;

  const _RegionFilter({
    required this.selectedRegion,
    required this.categoryColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: categoryColor.withOpacity(.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withOpacity(.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            decoration: BoxDecoration(
              color: categoryColor.withOpacity(.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.location_on_outlined,
              color: categoryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButton<String>(
              value: selectedRegion,
              hint: const TextCustom(
                text: 'اختر المنطقة',
                fontSize: 15,
                color: ColorsFrave.textSecondary,
              ),
              isExpanded: true,
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(16),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: categoryColor,
                size: 24,
              ),
              items: _regions
                  .map(
                    (region) => DropdownMenuItem(
                      value: region,
                      child: TextCustom(
                        text: region,
                        fontSize: 15,
                        color: ColorsFrave.textPrimary,
                        fontWeight: selectedRegion == region
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Posts List View
// ─────────────────────────────────────────────────────────────────────────────

class _PostsListView extends StatelessWidget {
  final ScrollController scrollController;
  final Color categoryColor;
  final void Function(int postId, bool isRead) onPostTapped;
  final Future<void> Function() onRetry;

  const _PostsListView({
    required this.scrollController,
    required this.categoryColor,
    required this.onPostTapped,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsBloc, PostsState>(
      builder: (context, state) {
        if (state is PostsLoading) return const LoadingWidget();
        if (state is PostsFailure) return CustomErrorWidget(onRetry: onRetry);

        if (state is PostsLoaded) {
          if (state.posts.isEmpty) return const EmptyWidget();

          return ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            itemCount: state.posts.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (_, index) {
              if (index < state.posts.length) {
                final post = state.posts[index];
                return PostWidget(
                  post: post,
                  onTap: () => onPostTapped(post.id, post.isRead),
                );
              }

              return state.hasReachedMax
                  ? const SizedBox.shrink()
                  : _LoadingIndicator(color: categoryColor);
            },
          );
        }

        return const LoadingWidget();
      },
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  final Color color;

  const _LoadingIndicator({required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: SizedBox(
          height: 28,
          width: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
        ),
      ),
    );
  }
}
