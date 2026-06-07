part of 'notifications_bloc.dart';

@immutable
sealed class NotificationsState {
  // Allow accessing unread count from any state (for badge)
  int get unreadCount => 0;
}

final class NotificationsInitial extends NotificationsState {}

final class NotificationsLoading extends NotificationsState {
  final int _unreadCount;

  NotificationsLoading({int unreadCount = 0}) : _unreadCount = unreadCount;

  @override
  int get unreadCount => _unreadCount;
}

final class NotificationsLoaded extends NotificationsState {
  final List<UserNotification> notifications;
  final int _unreadCount;
  final int currentPage;
  final bool hasMorePages;
  final bool isLoadingMore;
  final int totalCount;

  NotificationsLoaded({
    required this.notifications,
    required int unreadCount,
    required this.currentPage,
    required this.hasMorePages,
    this.isLoadingMore = false,
    this.totalCount = 0,
  }) : _unreadCount = unreadCount;

  @override
  int get unreadCount => _unreadCount;

  bool get isEmpty => notifications.isEmpty;
  bool get hasUnread => unreadCount > 0;

  NotificationsLoaded copyWith({
    List<UserNotification>? notifications,
    int? unreadCount,
    int? currentPage,
    bool? hasMorePages,
    bool? isLoadingMore,
    int? totalCount,
  }) {
    return NotificationsLoaded(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      currentPage: currentPage ?? this.currentPage,
      hasMorePages: hasMorePages ?? this.hasMorePages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

final class NotificationsFailure extends NotificationsState {
  final String error;
  final int _unreadCount;

  NotificationsFailure(this.error, {int unreadCount = 0})
    : _unreadCount = unreadCount;

  @override
  int get unreadCount => _unreadCount;
}
