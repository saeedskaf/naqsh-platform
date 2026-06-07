import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/bloc/notifications/notifications_bloc.dart';
import 'package:naqsh/domain/bloc/polls/polls_bloc.dart';
import 'package:naqsh/domain/bloc/posts/posts_bloc.dart';
import 'package:naqsh/presentation/screens/home/about_us_screen.dart';
import 'package:naqsh/presentation/screens/home/contact_us_screen.dart';
import 'package:naqsh/presentation/screens/home/notification_settings_screen.dart';
import 'package:naqsh/presentation/screens/home/tabs/home_tab.dart';
import 'package:naqsh/presentation/screens/home/tabs/join_us_tab.dart';
import 'package:naqsh/presentation/screens/home/tabs/notifications_tab.dart';
import 'package:naqsh/presentation/screens/home/tabs/polls_tab.dart';
import 'package:naqsh/presentation/screens/home/widgets/app_drawer.dart';
import 'package:naqsh/presentation/screens/login/login_screen.dart';
import 'package:naqsh/presentation/screens/posts/add_post_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';
import 'package:url_launcher/url_launcher.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

// No constants needed - all sizes are inline for better readability

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen
// ─────────────────────────────────────────────────────────────────────────────

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;

  late final AnimationController _fabController;
  late final Animation<double> _fabScaleAnim;

  static const _tabs = [HomeTab(), NotificationsTab(), JoinUsTab(), PollsTab()];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadInitialData();
  }

  void _setupAnimations() {
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabScaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _fabController.forward();
    });
  }

  Future<void> _loadInitialData() async {
    final token = await secureStorage.readToken();
    if (token != null && token.isNotEmpty && mounted) {
      context.read<NotificationsBloc>().add(OnFetchUnreadCountEvent());
    }
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: ColorsFrave.backgroundColor,
          extendBody: true,
          appBar: _MainAppBar(onMenuPressed: _openDrawer),
          drawer: AppDrawer(onTapItem: _handleDrawerNavigation),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _tabs[_currentIndex],
          ),
          bottomNavigationBar: _BottomNavBar(
            currentIndex: _currentIndex,
            onTap: _onNavTap,
          ),
          floatingActionButton: _AnimatedFab(
            animation: _fabScaleAnim,
            onPressed: _navigateToAddPost,
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
        ),
      ),
    );
  }

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  void _onNavTap(int index) {
    if (_currentIndex == index) return;

    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);

    switch (index) {
      case 0:
        context.read<PostsBloc>().add(OnRefreshUnreadCountEvent());
      case 1:
        context.read<NotificationsBloc>().add(OnLoadNotificationsEvent());
      case 3:
        context.read<PollsBloc>().add(OnRefreshPollsEvent());
    }
  }

  Future<void> _navigateToAddPost() async {
    HapticFeedback.mediumImpact();
    final isLoggedIn = await secureStorage.readToken() != null;

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddPostScreen()),
      );
    } else {
      _showLoginRequiredDialog();
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColorsFrave.primaryColor.withOpacity(.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.login_rounded,
                color: ColorsFrave.primaryColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'تسجيل الدخول مطلوب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'يجب تسجيل الدخول لإضافة منشور جديد',
              style: TextStyle(
                fontSize: 14,
                color: ColorsFrave.textSecondary.withOpacity(.8),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      side: BorderSide(
                        color: ColorsFrave.textSecondary.withOpacity(.3),
                      ),
                    ),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: ColorsFrave.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('تسجيل الدخول'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleDrawerNavigation(String route) {
    Navigator.pop(context);

    switch (route) {
      case 'login':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      case 'logout':
        secureStorage.deleteSecureStorage();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (_) => false,
        );
      case 'add_post':
        _navigateToAddPost();
      case 'notification_settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
        );
      case 'about':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AboutUsScreen()),
        );
      case 'contact':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactUsScreen()),
        );
      case 'privacy':
        _launchUrl('https://naqshalibtikar.com/privacy');
      case 'terms':
        _launchUrl('https://naqshalibtikar.com/terms');
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App Bar
// ─────────────────────────────────────────────────────────────────────────────

class _MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onMenuPressed;

  const _MainAppBar({required this.onMenuPressed});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ColorsFrave.surfaceColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: Hero(
        tag: 'app_logo',
        child: Image.asset('assets/logo.png', height: 40),
      ),
      leading: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _MenuButton(onPressed: onMenuPressed),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _MenuButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: ColorsFrave.primaryColor.withOpacity(.08),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            child: const Icon(
              Icons.menu_rounded,
              size: 22,
              color: ColorsFrave.primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom Navigation
// ─────────────────────────────────────────────────────────────────────────────

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'الرئيسية',
            isActive: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              return _NavItem(
                icon: Icons.notifications_outlined,
                activeIcon: Icons.notifications_rounded,
                label: 'الإشعارات',
                isActive: currentIndex == 1,
                badgeCount: state.unreadCount,
                onTap: () => onTap(1),
              );
            },
          ),
          // FAB Space
          const SizedBox(width: 56),
          _NavItem(
            icon: Icons.people_outline_rounded,
            activeIcon: Icons.people_rounded,
            label: 'انضم لنا',
            isActive: currentIndex == 2,
            onTap: () => onTap(2),
          ),
          _NavItem(
            icon: Icons.poll_outlined,
            activeIcon: Icons.poll_rounded,
            label: 'التصويت',
            isActive: currentIndex == 3,
            onTap: () => onTap(3),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? ColorsFrave.primaryColor.withOpacity(.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    isActive ? activeIcon : icon,
                    key: ValueKey(isActive),
                    color: isActive
                        ? ColorsFrave.primaryColor
                        : ColorsFrave.textSecondary.withOpacity(.6),
                    size: 24,
                  ),
                ),
                if (badgeCount > 0) _Badge(count: badgeCount),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: isActive
                  ? Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ColorsFrave.primaryColor,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;

  const _Badge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -4,
      left: -8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade400, Colors.red.shade600],
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        constraints: const BoxConstraints(minWidth: 18),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated FAB
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedFab extends StatefulWidget {
  final Animation<double> animation;
  final VoidCallback onPressed;

  const _AnimatedFab({required this.animation, required this.onPressed});

  @override
  State<_AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<_AnimatedFab> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: widget.animation,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _isPressed ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeInOut,
          child: Container(
            width: 56,
            height: 56,
            margin: const EdgeInsets.only(top: 40),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ColorsFrave.primaryLight, ColorsFrave.primaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: ColorsFrave.primaryColor.withOpacity(.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}
