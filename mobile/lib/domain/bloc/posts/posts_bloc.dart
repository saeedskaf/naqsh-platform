import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:naqsh/domain/models/response/posts_response.dart';
import 'package:naqsh/domain/models/response/unread_count_response.dart';
import 'package:naqsh/domain/services/posts_services.dart';

part 'posts_event.dart';
part 'posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc() : super(PostsInitial()) {
    on<OnGetPostsEvent>(_onGetPosts);
    on<OnLoadUnreadCountEvent>(_onLoadUnreadCount);
    on<OnRefreshUnreadCountEvent>(_onRefreshUnreadCount);
    on<OnMarkPostAsReadEvent>(_onMarkPostAsRead);
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Get Posts
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onGetPosts(
    OnGetPostsEvent event,
    Emitter<PostsState> emit,
  ) async {
    // Validate required type parameter
    if (event.type == null || event.type!.isEmpty) {
      emit(PostsFailure('Post type is required'));
      return;
    }

    final page = event.page ?? 1;
    final pageSize = event.pageSize ?? 10;
    final isFirstPage = page == 1;

    // Preserve unread count from current state
    final currentUnreadCount = _extractUnreadCount(state);

    // Show loading only on first page
    if (isFirstPage) {
      emit(PostsLoading());
    }

    try {
      final response = await postsServices.getPosts(
        page: page,
        pageSize: pageSize,
        type: event.type!,
        region: event.region,
      );

      // Merge with existing posts on pagination
      final previousPosts = _extractPosts(state, isFirstPage);
      final mergedPosts = isFirstPage
          ? List<Post>.from(response.results)
          : [...previousPosts, ...response.results];

      final hasReachedMax =
          response.currentPage >= response.totalPages ||
          response.results.isEmpty;

      emit(
        PostsLoaded(
          posts: mergedPosts,
          currentPage: response.currentPage,
          totalPages: response.totalPages,
          hasReachedMax: hasReachedMax,
          unreadCount: currentUnreadCount,
        ),
      );

      // Refresh unread count after loading first page
      if (isFirstPage) {
        add(OnRefreshUnreadCountEvent());
      }
    } catch (e) {
      emit(PostsFailure(_formatError(e)));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Load Unread Count
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onLoadUnreadCount(
    OnLoadUnreadCountEvent event,
    Emitter<PostsState> emit,
  ) async {
    // Only show loading if we don't have posts
    if (state is! PostsLoaded) {
      emit(UnreadCountLoading());
    }

    try {
      final response = await postsServices.getUnreadCount();
      _emitWithUnreadCount(emit, response);
    } catch (e) {
      // Only emit failure if we have no useful state
      if (state is PostsInitial || state is UnreadCountLoading) {
        emit(PostsFailure(_formatError(e)));
      }
      // Otherwise silently keep current state
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Refresh Unread Count
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onRefreshUnreadCount(
    OnRefreshUnreadCountEvent event,
    Emitter<PostsState> emit,
  ) async {
    try {
      final response = await postsServices.getUnreadCount();
      _emitWithUnreadCount(emit, response);
    } catch (e) {
      // Silent fail for refresh - keep current state
      debugPrint('Failed to refresh unread count: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Mark Post as Read
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onMarkPostAsRead(
    OnMarkPostAsReadEvent event,
    Emitter<PostsState> emit,
  ) async {
    try {
      final success = await postsServices.markAsRead(event.postId);

      if (success && state is PostsLoaded) {
        final currentState = state as PostsLoaded;

        // Update the post's read status
        final updatedPosts = currentState.posts.map((post) {
          if (post.id == event.postId) {
            return post.copyWith(isRead: true);
          }
          return post;
        }).toList();

        emit(currentState.copyWith(posts: updatedPosts));
      }
    } catch (e) {
      debugPrint('Failed to mark post as read: $e');
    }

    // Always refresh unread count
    add(OnRefreshUnreadCountEvent());
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Helpers
  // ───────────────────────────────────────────────────────────────────────────

  UnreadCountResponse? _extractUnreadCount(PostsState state) {
    if (state is PostsLoaded) return state.unreadCount;
    if (state is UnreadCountLoaded) return state.unreadCount;
    return null;
  }

  List<Post> _extractPosts(PostsState state, bool isFirstPage) {
    if (isFirstPage) return const [];
    if (state is PostsLoaded) return state.posts;
    return const [];
  }

  void _emitWithUnreadCount(
    Emitter<PostsState> emit,
    UnreadCountResponse response,
  ) {
    if (state is PostsLoaded) {
      emit((state as PostsLoaded).copyWith(unreadCount: response));
    } else {
      emit(UnreadCountLoaded(response));
    }
  }

  String _formatError(Object error) {
    final message = error.toString();
    // Remove "Exception: " prefix if present
    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }
    return message;
  }
}
