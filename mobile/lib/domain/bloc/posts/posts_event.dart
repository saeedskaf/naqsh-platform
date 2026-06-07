part of 'posts_bloc.dart';

@immutable
sealed class PostsEvent {}

class OnGetPostsEvent extends PostsEvent {
  final int? page;
  final int? pageSize;
  final String? type;
  final String? region;

  OnGetPostsEvent(this.page, this.pageSize, this.type, {this.region});
}

class OnLoadUnreadCountEvent extends PostsEvent {}

class OnRefreshUnreadCountEvent extends PostsEvent {}

class OnMarkPostAsReadEvent extends PostsEvent {
  final int postId;

  OnMarkPostAsReadEvent(this.postId);
}
