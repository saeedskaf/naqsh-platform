import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/bloc/notifications/notifications_bloc.dart';
import 'package:naqsh/domain/models/response/notification_response.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/screens/login/login_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';
import 'package:naqsh/domain/services/deep_link_navigator.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kScrollThreshold = 200.0;

const _kCategoryInfo = <String, ({IconData icon, Color color})>{
  'jobs': (icon: Icons.work_outline_rounded, color: Color(0xFF5B7C99)),
  'training': (icon: Icons.school_outlined, color: Color(0xFFB47EB3)),
  'activities': (icon: Icons.celebration_outlined, color: Color(0xFFE8956F)),
  'ads': (icon: Icons.campaign_outlined, color: Color(0xFFD4879C)),
};

// ─────────────────────────────────────────────────────────────────────────────
// Notifications Tab
// ─────────────────────────────────────────────────────────────────────────────

class NotificationsTab extends StatefulWidget {
  const NotificationsTab({super.key});

  @override
  State<NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  final _scrollController = ScrollController();
  bool _isLoggedIn = false;
  bool _isCheckingAuth = true;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoad();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndLoad() async {
    final token = await secureStorage.readToken();
    final loggedIn = token != null && token.isNotEmpty;

    if (mounted) {
      setState(() {
        _isLoggedIn = loggedIn;
        _isCheckingAuth = false;
      });
      // Don't auto-load here - MainScreen will trigger load when tab is selected
    }
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _kScrollThreshold) {
      context.read<NotificationsBloc>().add(OnLoadMoreNotificationsEvent());
    }
  }

  Future<void> _refresh() async {
    context.read<NotificationsBloc>().add(OnRefreshNotificationsEvent());
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _markAllAsRead() {
    context.read<NotificationsBloc>().add(OnMarkAllNotificationsAsReadEvent());
  }

  Future<void> _onNotificationTap(UserNotification notification) async {
    // Prevent double-tap while navigating
    if (_isNavigating) return;

    if (notification.isUnread) {
      context.read<NotificationsBloc>().add(
        OnMarkNotificationAsReadEvent(notification.id),
      );
    }

    if (notification.postId > 0) {
      setState(() => _isNavigating = true);

      try {
        await DeepLinkNavigator.navigateToPost(
          postId: notification.postId,
          showErrorSnackbar: false, // Handle error ourselves for retry option
        );
      } catch (e) {
        debugPrint('❌ Error navigating from notification: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('فشل في فتح المنشور، يرجى المحاولة مرة أخرى'),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'إعادة المحاولة',
                textColor: Colors.white,
                onPressed: () => _onNotificationTap(notification),
              ),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isNavigating = false);
        }
      }
    }
  }

  void _navigateToLogin() {
    Navigator.push(context, routeFrave(page: const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return const Center(
        child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
      );
    }

    if (!_isLoggedIn) {
      return _LoginRequiredView(onLoginPressed: _navigateToLogin);
    }

    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        if (state is NotificationsLoading) {
          return const Center(
            child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
          );
        }

        if (state is NotificationsFailure) {
          return _ErrorView(error: state.error, onRetry: _refresh);
        }

        if (state is NotificationsLoaded && state.currentPage > 0) {
          return _NotificationsList(
            state: state,
            scrollController: _scrollController,
            onRefresh: _refresh,
            onMarkAllAsRead: _markAllAsRead,
            onNotificationTap: _onNotificationTap,
            isNavigating: _isNavigating,
          );
        }

        // Initial or count-only state - show loading
        return const Center(
          child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Login Required View
// ─────────────────────────────────────────────────────────────────────────────

class _LoginRequiredView extends StatelessWidget {
  final VoidCallback onLoginPressed;

  const _LoginRequiredView({required this.onLoginPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorsFrave.primaryColor.withOpacity(.1),
                border: Border.all(
                  color: ColorsFrave.primaryColor.withOpacity(.2),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 64,
                color: ColorsFrave.primaryColor.withOpacity(.5),
              ),
            ),
            const SizedBox(height: 32),
            const TextCustom(
              text: 'تسجيل الدخول مطلوب',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const TextCustom(
              text: 'يرجى تسجيل الدخول لعرض الإشعارات',
              fontSize: 15,
              color: ColorsFrave.textSecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: FilledButton.icon(
                onPressed: onLoginPressed,
                icon: const Icon(Icons.login_rounded),
                label: const Text(
                  'تسجيل الدخول',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: ColorsFrave.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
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
// Error View
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withOpacity(.1),
                border: Border.all(color: Colors.red.withOpacity(.2), width: 2),
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.withOpacity(.5),
              ),
            ),
            const SizedBox(height: 32),
            const TextCustom(
              text: 'حدث خطأ أثناء تحميل الإشعارات',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextCustom(
              text: error,
              fontSize: 14,
              color: ColorsFrave.textSecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: FilledButton.styleFrom(
                backgroundColor: ColorsFrave.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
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
// Notifications List
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationsList extends StatelessWidget {
  final NotificationsLoaded state;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onMarkAllAsRead;
  final Future<void> Function(UserNotification) onNotificationTap;
  final bool isNavigating;

  const _NotificationsList({
    required this.state,
    required this.scrollController,
    required this.onRefresh,
    required this.onMarkAllAsRead,
    required this.onNotificationTap,
    required this.isNavigating,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: onRefresh,
          color: ColorsFrave.primaryColor,
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            itemCount: _calculateItemCount(),
            itemBuilder: (context, index) => _buildItem(index),
          ),
        ),
        // Loading overlay when navigating
        if (isNavigating)
          Container(
            color: Colors.black.withOpacity(0.1),
            child: const Center(
              child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
            ),
          ),
      ],
    );
  }

  int _calculateItemCount() {
    // Header + notifications + footer (loading/end indicator)
    return 1 +
        (state.notifications.isEmpty ? 1 : state.notifications.length + 1);
  }

  Widget _buildItem(int index) {
    // Header
    if (index == 0) {
      return _NotificationsHeader(
        unreadCount: state.unreadCount,
        hasUnread: state.hasUnread,
        onMarkAllAsRead: onMarkAllAsRead,
      );
    }

    // Empty state
    if (state.notifications.isEmpty && index == 1) {
      return const _EmptyNotificationsView();
    }

    // Notification items
    final notificationIndex = index - 1;
    if (notificationIndex < state.notifications.length) {
      return _NotificationCard(
        notification: state.notifications[notificationIndex],
        onTap: () => onNotificationTap(state.notifications[notificationIndex]),
      );
    }

    // Footer
    return _buildFooter();
  }

  Widget _buildFooter() {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
        ),
      );
    }

    if (!state.hasMorePages && state.notifications.isNotEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: TextCustom(
            text: 'لا توجد إشعارات إضافية',
            fontSize: 14,
            color: ColorsFrave.textTertiary,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Notifications Header
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationsHeader extends StatelessWidget {
  final int unreadCount;
  final bool hasUnread;
  final VoidCallback onMarkAllAsRead;

  const _NotificationsHeader({
    required this.unreadCount,
    required this.hasUnread,
    required this.onMarkAllAsRead,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TextCustom(
                text: 'الإشعارات',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.textPrimary,
              ),
              if (hasUnread) ...[
                const SizedBox(height: 4),
                _UnreadBadge(count: unreadCount),
              ],
            ],
          ),
          if (hasUnread)
            TextButton.icon(
              onPressed: onMarkAllAsRead,
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('تعليم الكل كمقروء'),
              style: TextButton.styleFrom(
                foregroundColor: ColorsFrave.primaryColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;

  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextCustom(
        text: '$count غير مقروء',
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty Notifications View
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyNotificationsView extends StatelessWidget {
  const _EmptyNotificationsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            const TextCustom(
              text: 'لا توجد إشعارات',
              fontSize: 18,
              color: ColorsFrave.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Card
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  final UserNotification notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  ({IconData icon, Color color}) get _categoryInfo {
    return _kCategoryInfo[notification.postCategory] ??
        (icon: Icons.notifications_outlined, color: ColorsFrave.primaryColor);
  }

  @override
  Widget build(BuildContext context) {
    final info = _categoryInfo;
    final isUnread = notification.isUnread;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnread
              ? info.color.withOpacity(.05)
              : ColorsFrave.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnread
                ? info.color.withOpacity(.2)
                : ColorsFrave.primaryColor.withOpacity(.1),
            width: isUnread ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CategoryIcon(icon: info.icon, color: info.color),
            const SizedBox(width: 12),
            Expanded(
              child: _NotificationContent(
                notification: notification,
                iconColor: info.color,
              ),
            ),
          ],
        ),
      ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _NotificationContent extends StatelessWidget {
  final UserNotification notification;
  final Color iconColor;

  const _NotificationContent({
    required this.notification,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextCustom(
                text: notification.title,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.textPrimary,
              ),
            ),
            if (notification.isUnread) _UnreadDot(color: iconColor),
          ],
        ),
        const SizedBox(height: 4),
        TextCustom(
          text: notification.body,
          fontSize: 14,
          color: ColorsFrave.textSecondary,
          maxLines: 2,
          textOverflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        _TimeStamp(dateTime: notification.createdAt),
      ],
    );
  }
}

class _UnreadDot extends StatelessWidget {
  final Color color;

  const _UnreadDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _TimeStamp extends StatelessWidget {
  final DateTime dateTime;

  const _TimeStamp({required this.dateTime});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.access_time_rounded,
          size: 12,
          color: ColorsFrave.textTertiary,
        ),
        const SizedBox(width: 4),
        TextCustom(
          text: _formatTime(dateTime),
          fontSize: 12,
          color: ColorsFrave.textTertiary,
        ),
      ],
    );
  }

  static String _formatTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);

    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
