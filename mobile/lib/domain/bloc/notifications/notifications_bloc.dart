import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:naqsh/domain/models/response/notification_response.dart';
import 'package:naqsh/domain/services/notification_services.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc() : super(NotificationsInitial()) {
    on<OnLoadNotificationsEvent>(_onLoadNotifications);
    on<OnRefreshNotificationsEvent>(_onRefreshNotifications);
    on<OnLoadMoreNotificationsEvent>(_onLoadMoreNotifications);
    on<OnFetchUnreadCountEvent>(_onFetchUnreadCount);
    on<OnMarkNotificationAsReadEvent>(_onMarkNotificationAsRead);
    on<OnMarkAllNotificationsAsReadEvent>(_onMarkAllNotificationsAsRead);
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Fetch Unread Count Only (lightweight, for badge on app start)
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onFetchUnreadCount(
    OnFetchUnreadCountEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final unreadCount = await notificationServices.getUnreadCount();

      // If we already have loaded state, just update the count
      if (state is NotificationsLoaded) {
        emit((state as NotificationsLoaded).copyWith(unreadCount: unreadCount));
      } else {
        // Emit a minimal loaded state with just the count
        emit(
          NotificationsLoaded(
            notifications: const [],
            unreadCount: unreadCount,
            currentPage: 0,
            hasMorePages: true,
            totalCount: unreadCount,
          ),
        );
      }
    } catch (e) {
      debugPrint('Failed to fetch unread count: $e');
      // Don't emit failure - just keep current state
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Load Notifications
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onLoadNotifications(
    OnLoadNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    // Preserve unread count during loading
    final currentCount = state.unreadCount;
    emit(NotificationsLoading(unreadCount: currentCount));

    try {
      final response = await notificationServices.getNotifications(
        page: 1,
        status: event.status,
      );

      final unreadCount = await notificationServices.getUnreadCount();

      emit(
        NotificationsLoaded(
          notifications: response.results,
          unreadCount: unreadCount,
          currentPage: 1,
          hasMorePages: response.next != null,
          totalCount: response.count,
        ),
      );
    } catch (e) {
      emit(NotificationsFailure(_formatError(e), unreadCount: currentCount));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Refresh Notifications
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onRefreshNotifications(
    OnRefreshNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final response = await notificationServices.getNotifications(page: 1);
      final unreadCount = await notificationServices.getUnreadCount();

      emit(
        NotificationsLoaded(
          notifications: response.results,
          unreadCount: unreadCount,
          currentPage: 1,
          hasMorePages: response.next != null,
          totalCount: response.count,
        ),
      );
    } catch (e) {
      // If refresh fails and we have existing data, keep it
      if (state is NotificationsLoaded) {
        debugPrint('Failed to refresh notifications: $e');
        return;
      }
      emit(NotificationsFailure(_formatError(e)));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Load More Notifications
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onLoadMoreNotifications(
    OnLoadMoreNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    // Don't load if already loading or no more pages
    if (currentState.isLoadingMore || !currentState.hasMorePages) return;

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final response = await notificationServices.getNotifications(
        page: nextPage,
      );

      emit(
        currentState.copyWith(
          notifications: [...currentState.notifications, ...response.results],
          currentPage: nextPage,
          hasMorePages: response.next != null,
          isLoadingMore: false,
          totalCount: response.count,
        ),
      );
    } catch (e) {
      // Keep existing data on pagination failure
      debugPrint('Failed to load more notifications: $e');
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Mark Single Notification as Read
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onMarkNotificationAsRead(
    OnMarkNotificationAsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    // Find the notification
    final targetIndex = currentState.notifications.indexWhere(
      (n) => n.id == event.notificationId,
    );
    if (targetIndex == -1) return;

    final target = currentState.notifications[targetIndex];

    // Skip if already read
    if (target.isRead) return;

    // Optimistically update UI
    final updatedNotifications = _updateNotificationAtIndex(
      currentState.notifications,
      targetIndex,
      target.markAsRead(),
    );

    final newUnreadCount = (currentState.unreadCount - 1).clamp(
      0,
      currentState.totalCount,
    );

    emit(
      currentState.copyWith(
        notifications: updatedNotifications,
        unreadCount: newUnreadCount,
      ),
    );

    // Call backend
    final success = await notificationServices.markNotificationsAsRead(
      notificationIds: [event.notificationId],
    );

    // Revert on failure
    if (!success) {
      emit(currentState);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Mark All Notifications as Read
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onMarkAllNotificationsAsRead(
    OnMarkAllNotificationsAsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    // Skip if nothing to mark
    if (currentState.unreadCount == 0) return;

    // Store original state for potential rollback
    final originalState = currentState;

    // Optimistically mark all as read
    final updatedNotifications = currentState.notifications.map((notification) {
      return notification.isUnread ? notification.markAsRead() : notification;
    }).toList();

    emit(
      currentState.copyWith(
        notifications: updatedNotifications,
        unreadCount: 0,
      ),
    );

    // Send empty array to mark ALL notifications as read on backend
    final success = await notificationServices.markNotificationsAsRead(
      notificationIds: [],
    );

    if (success) {
      // Refresh to sync with backend
      add(OnRefreshNotificationsEvent());
    } else {
      // Revert on failure
      emit(originalState);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Helpers
  // ───────────────────────────────────────────────────────────────────────────

  List<UserNotification> _updateNotificationAtIndex(
    List<UserNotification> notifications,
    int index,
    UserNotification updated,
  ) {
    return [
      ...notifications.sublist(0, index),
      updated,
      ...notifications.sublist(index + 1),
    ];
  }

  String _formatError(Object error) {
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }
    return message;
  }
}
