part of 'polls_bloc.dart';

@immutable
sealed class PollsState {}

// ─────────────────────────────────────────────────────────────────────────────
// Initial & Loading States
// ─────────────────────────────────────────────────────────────────────────────

final class PollsInitial extends PollsState {}

final class PollsLoading extends PollsState {}

final class PollLoading extends PollsState {}

// ─────────────────────────────────────────────────────────────────────────────
// Loaded States
// ─────────────────────────────────────────────────────────────────────────────

final class PollsLoaded extends PollsState {
  final List<Poll> polls;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final int totalCount;

  PollsLoaded({
    required this.polls,
    required this.currentPage,
    required this.totalPages,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.totalCount = 0,
  });

  bool get isEmpty => polls.isEmpty;
  bool get hasPolls => polls.isNotEmpty;

  /// Get active polls only
  List<Poll> get activePolls => polls.where((p) => p.isOpen).toList();

  /// Get closed polls only
  List<Poll> get closedPolls => polls.where((p) => p.isClosed).toList();

  /// Get polls user has voted in
  List<Poll> get votedPolls => polls.where((p) => p.userVoted).toList();

  PollsLoaded copyWith({
    List<Poll>? polls,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    bool? isLoadingMore,
    int? totalCount,
  }) {
    return PollsLoaded(
      polls: polls ?? this.polls,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

/// Single poll detail loaded
final class PollDetailLoaded extends PollsState {
  final Poll poll;

  PollDetailLoaded({required this.poll});
}

// ─────────────────────────────────────────────────────────────────────────────
// Voting States
// ─────────────────────────────────────────────────────────────────────────────

/// Currently voting
final class PollsVoting extends PollsState {
  final int pollId;
  final int choiceId;
  final PollsLoaded previousState;

  PollsVoting({
    required this.pollId,
    required this.choiceId,
    required this.previousState,
  });
}

/// Vote was successful
final class PollsVoteSuccess extends PollsState {
  final Poll poll;
  final PollsLoaded previousState;

  PollsVoteSuccess({required this.poll, required this.previousState});
}

/// Vote failed
final class PollsVoteFailure extends PollsState {
  final String error;
  final PollsLoaded previousState;

  PollsVoteFailure({required this.error, required this.previousState});
}

// ─────────────────────────────────────────────────────────────────────────────
// Error State
// ─────────────────────────────────────────────────────────────────────────────

final class PollsFailure extends PollsState {
  final String error;

  PollsFailure(this.error);
}
