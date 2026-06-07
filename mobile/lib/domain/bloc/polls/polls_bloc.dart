import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:naqsh/domain/models/response/polls_response.dart';
import 'package:naqsh/domain/services/polls_services.dart';

part 'polls_event.dart';
part 'polls_state.dart';

class PollsBloc extends Bloc<PollsEvent, PollsState> {
  PollsBloc() : super(PollsInitial()) {
    on<OnLoadPollsEvent>(_onLoadPolls);
    on<OnRefreshPollsEvent>(_onRefreshPolls);
    on<OnLoadMorePollsEvent>(_onLoadMorePolls);
    on<OnVoteEvent>(_onVote);
    on<OnLoadSinglePollEvent>(_onLoadSinglePoll);
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Load Polls
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onLoadPolls(
    OnLoadPollsEvent event,
    Emitter<PollsState> emit,
  ) async {
    emit(PollsLoading());

    try {
      final response = await pollsServices.getPolls(
        page: 1,
        pageSize: event.pageSize ?? 10,
        search: event.search,
        ordering: event.ordering,
      );

      emit(
        PollsLoaded(
          polls: response.results,
          currentPage: 1,
          totalPages: response.totalPages,
          hasReachedMax: response.next == null,
          totalCount: response.count,
        ),
      );
    } catch (e) {
      emit(PollsFailure(_formatError(e)));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Refresh Polls
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onRefreshPolls(
    OnRefreshPollsEvent event,
    Emitter<PollsState> emit,
  ) async {
    try {
      final response = await pollsServices.getPolls(page: 1);

      emit(
        PollsLoaded(
          polls: response.results,
          currentPage: 1,
          totalPages: response.totalPages,
          hasReachedMax: response.next == null,
          totalCount: response.count,
        ),
      );
    } catch (e) {
      // Keep existing data on refresh failure
      if (state is PollsLoaded) {
        debugPrint('Failed to refresh polls: $e');
        return;
      }
      emit(PollsFailure(_formatError(e)));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Load More Polls
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onLoadMorePolls(
    OnLoadMorePollsEvent event,
    Emitter<PollsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PollsLoaded) return;

    // Don't load if already loading or no more pages
    if (currentState.isLoadingMore || currentState.hasReachedMax) return;

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final response = await pollsServices.getPolls(page: nextPage);

      emit(
        currentState.copyWith(
          polls: [...currentState.polls, ...response.results],
          currentPage: nextPage,
          hasReachedMax: response.next == null,
          isLoadingMore: false,
          totalCount: response.count,
        ),
      );
    } catch (e) {
      // Keep existing data on pagination failure
      debugPrint('Failed to load more polls: $e');
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Vote
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onVote(OnVoteEvent event, Emitter<PollsState> emit) async {
    final currentState = state;
    if (currentState is! PollsLoaded) return;

    // Find the poll being voted on
    final pollIndex = currentState.polls.indexWhere(
      (p) => p.id == event.pollId,
    );
    if (pollIndex == -1) return;

    final poll = currentState.polls[pollIndex];

    // Check if user can vote
    if (!poll.canVote) {
      emit(
        PollsVoteFailure(
          error: poll.userVoted ? 'لقد قمت بالتصويت مسبقاً' : 'التصويت مغلق',
          previousState: currentState,
        ),
      );
      return;
    }

    // Show voting state
    emit(
      PollsVoting(
        pollId: event.pollId,
        choiceId: event.choiceId,
        previousState: currentState,
      ),
    );

    try {
      // Submit vote and get updated poll
      final updatedPoll = await pollsServices.vote(
        pollId: event.pollId,
        choiceId: event.choiceId,
      );

      // Update the poll in the list
      final updatedPolls = _updatePollAtIndex(
        currentState.polls,
        pollIndex,
        updatedPoll,
      );

      emit(
        PollsVoteSuccess(
          poll: updatedPoll,
          previousState: currentState.copyWith(polls: updatedPolls),
        ),
      );

      // Return to loaded state with updated polls
      emit(currentState.copyWith(polls: updatedPolls));
    } on VoteException catch (e) {
      emit(PollsVoteFailure(error: e.message, previousState: currentState));
      emit(currentState); // Return to previous state
    } on AuthException catch (e) {
      emit(PollsVoteFailure(error: e.message, previousState: currentState));
      emit(currentState);
    } catch (e) {
      emit(
        PollsVoteFailure(error: _formatError(e), previousState: currentState),
      );
      emit(currentState);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Load Single Poll
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _onLoadSinglePoll(
    OnLoadSinglePollEvent event,
    Emitter<PollsState> emit,
  ) async {
    emit(PollLoading());

    try {
      final poll = await pollsServices.getPollById(event.pollId);
      emit(PollDetailLoaded(poll: poll));
    } catch (e) {
      emit(PollsFailure(_formatError(e)));
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Helpers
  // ───────────────────────────────────────────────────────────────────────────

  List<Poll> _updatePollAtIndex(List<Poll> polls, int index, Poll updated) {
    return [...polls.sublist(0, index), updated, ...polls.sublist(index + 1)];
  }

  String _formatError(Object error) {
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }
    return message;
  }
}
