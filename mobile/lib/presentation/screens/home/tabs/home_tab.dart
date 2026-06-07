import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/domain/bloc/advertisements/advertisements_bloc.dart';
import 'package:naqsh/domain/bloc/posts/posts_bloc.dart';
import 'package:naqsh/domain/models/response/unread_count_response.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/components/ad_banner.dart';
import 'package:naqsh/presentation/screens/home/widgets/service_card.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Service Data
// ─────────────────────────────────────────────────────────────────────────────

class _ServiceData {
  final String title;
  final String subtitle;
  final String type;
  final IconData icon;
  final Color color;
  final String image;

  const _ServiceData({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.icon,
    required this.color,
    required this.image,
  });
}

const _services = [
  _ServiceData(
    title: 'الوظائف',
    subtitle: 'فرص عمل متميزة',
    type: 'jobs',
    icon: Icons.work_outline_rounded,
    color: Color(0xFF5B7C99),
    image: 'assets/jobs.png',
  ),
  _ServiceData(
    title: 'التدريب والتأهيل',
    subtitle: 'طور مهاراتك',
    type: 'training',
    icon: Icons.school_outlined,
    color: Color(0xFFB47EB3),
    image: 'assets/training.png',
  ),
  _ServiceData(
    title: 'الإعلانات',
    subtitle: 'عروض وخدمات',
    type: 'ads',
    icon: Icons.campaign_outlined,
    color: Color(0xFFD4879C),
    image: 'assets/adv.png',
  ),
  _ServiceData(
    title: 'المقابلات والفعاليات',
    subtitle: 'محتوى ملهم وأنشطة متنوعة',
    type: 'activities',
    icon: Icons.celebration_outlined,
    color: Color(0xFF6B9FAE),
    image: 'assets/articles.png',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Home Tab
// ─────────────────────────────────────────────────────────────────────────────

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadData();
  }

  void _setupAnimations() {
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostsBloc>().add(OnLoadUnreadCountEvent());
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: ColorsFrave.primaryColor,
      backgroundColor: ColorsFrave.surfaceColor,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8),
              _HeroSection(),
              SizedBox(height: 24),
              _AdSection(),
              SizedBox(height: 28),
              _SectionHeader(),
              SizedBox(height: 16),
              _ServicesGrid(),
              SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onRefresh() async {
    context.read<PostsBloc>().add(OnRefreshUnreadCountEvent());
    await Future.delayed(const Duration(milliseconds: 500));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Section
// ─────────────────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [ColorsFrave.primaryColor, ColorsFrave.primaryLight],
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  text: 'مرحباً بك في نقش',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                SizedBox(height: 2),
                TextCustom(
                  text: 'منصتك للإبداع والابتكار والتواصل',
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: Colors.white70,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ad Section
// ─────────────────────────────────────────────────────────────────────────────

class _AdSection extends StatelessWidget {
  const _AdSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdvertisementsBloc, AdvertisementsState>(
      builder: (context, state) {
        if (state is! AdvertisementsLoaded || state.advertisements.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AdBanner(items: state.advertisements),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Header
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsBloc, PostsState>(
      builder: (context, state) {
        final totalUnread = _extractTotalUnread(state);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TextCustom(
                      text: 'الخدمات',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave.textPrimary,
                    ),
                    const SizedBox(height: 4),
                    TextCustom(
                      text: 'اختر القسم المناسب لك',
                      fontSize: 14,
                      color: ColorsFrave.textSecondary.withOpacity(0.8),
                    ),
                  ],
                ),
              ),
              if (totalUnread > 0) _UnreadBadge(count: totalUnread),
            ],
          ),
        );
      },
    );
  }

  int _extractTotalUnread(PostsState state) {
    if (state is PostsLoaded && state.unreadCount != null) {
      return state.totalUnread;
    } else if (state is UnreadCountLoaded) {
      return state.totalUnread;
    }
    return 0;
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;

  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.red.shade600],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        '$count جديد',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Services Grid
// ─────────────────────────────────────────────────────────────────────────────

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsBloc, PostsState>(
      builder: (context, state) {
        final unreadCounts = _extractUnreadCounts(state);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 16) / 2;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: _services.asMap().entries.map((entry) {
                  final index = entry.key;
                  final service = entry.value;

                  return ServiceCard(
                    title: service.title,
                    subtitle: service.subtitle,
                    icon: service.icon,
                    color: service.color,
                    type: service.type,
                    width: cardWidth,
                    unreadCount: unreadCounts[service.type] ?? 0,
                    backgroundImage: service.image,
                    animationDelay: index * 100,
                  );
                }).toList(),
              );
            },
          ),
        );
      },
    );
  }

  Map<String, int> _extractUnreadCounts(PostsState state) {
    UnreadByCategory? unread;

    if (state is PostsLoaded && state.unreadCount != null) {
      unread = state.unreadCount!.unreadByCategory;
    } else if (state is UnreadCountLoaded) {
      unread = state.unreadCount.unreadByCategory;
    }

    if (unread == null) return {};

    return {
      'jobs': unread.jobs,
      'training': unread.training,
      'activities': unread.activities,
      'ads': unread.ads,
    };
  }
}
