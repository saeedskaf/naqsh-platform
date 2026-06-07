part of 'notifications_bloc.dart';

@immutable
sealed class NotificationsEvent {}

class OnLoadNotificationsEvent extends NotificationsEvent {
  final String? status;

  OnLoadNotificationsEvent({this.status});
}

class OnRefreshNotificationsEvent extends NotificationsEvent {}

class OnLoadMoreNotificationsEvent extends NotificationsEvent {}

class OnFetchUnreadCountEvent extends NotificationsEvent {}

class OnMarkNotificationAsReadEvent extends NotificationsEvent {
  final int notificationId;

  OnMarkNotificationAsReadEvent(this.notificationId);
}

class OnMarkAllNotificationsAsReadEvent extends NotificationsEvent {}
