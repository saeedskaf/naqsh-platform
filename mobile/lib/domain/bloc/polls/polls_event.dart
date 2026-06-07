part of 'polls_bloc.dart';

@immutable
sealed class PollsEvent {}

/// Load polls with optional filters
class OnLoadPollsEvent extends PollsEvent {
  final int? pageSize;
  final String? search;
  final String? ordering;

  OnLoadPollsEvent({this.pageSize, this.search, this.ordering});
}

/// Refresh polls list
class OnRefreshPollsEvent extends PollsEvent {}

/// Load more polls (pagination)
class OnLoadMorePollsEvent extends PollsEvent {}

/// Vote in a poll
class OnVoteEvent extends PollsEvent {
  final int pollId;
  final int choiceId;

  OnVoteEvent({required this.pollId, required this.choiceId});
}

/// Load a single poll by ID
class OnLoadSinglePollEvent extends PollsEvent {
  final int pollId;

  OnLoadSinglePollEvent(this.pollId);
}
