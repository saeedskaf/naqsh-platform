part of 'posts_bloc.dart';

@immutable
sealed class PostsState {}

final class PostsInitial extends PostsState {}

final class PostsLoading extends PostsState {}

final class PostsLoaded extends PostsState {
  final List<Post> posts;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  final UnreadCountResponse? unreadCount;

  PostsLoaded({
    required this.posts,
    required this.currentPage,
    required this.totalPages,
    this.hasReachedMax = false,
    this.unreadCount,
  });

  int getUnreadCountForCategory(String category) {
    return unreadCount?.unreadByCategory.getCountByType(category) ?? 0;
  }

  int get totalUnread => unreadCount?.totalUnread ?? 0;

  PostsLoaded copyWith({
    List<Post>? posts,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    UnreadCountResponse? unreadCount,
  }) {
    return PostsLoaded(
      posts: posts ?? this.posts,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

final class PostsFailure extends PostsState {
  final String error;

  PostsFailure(this.error);
}

final class UnreadCountLoading extends PostsState {}

final class UnreadCountLoaded extends PostsState {
  final UnreadCountResponse unreadCount;

  UnreadCountLoaded(this.unreadCount);

  int getUnreadCountForCategory(String category) {
    return unreadCount.unreadByCategory.getCountByType(category);
  }

  int get totalUnread => unreadCount.totalUnread;
}
