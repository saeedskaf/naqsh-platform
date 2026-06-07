import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/bloc/polls/polls_bloc.dart';
import 'package:naqsh/domain/models/response/polls_response.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/screens/login/login_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kScrollThreshold = 200.0;

// ─────────────────────────────────────────────────────────────────────────────
// Polls Tab
// ─────────────────────────────────────────────────────────────────────────────

class PollsTab extends StatefulWidget {
  const PollsTab({super.key});

  @override
  State<PollsTab> createState() => _PollsTabState();
}

class _PollsTabState extends State<PollsTab> {
  final _scrollController = ScrollController();
  bool _isLoggedIn = false;
  bool _isCheckingAuth = true;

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

      context.read<PollsBloc>().add(OnLoadPollsEvent());
    }
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _kScrollThreshold) {
      context.read<PollsBloc>().add(OnLoadMorePollsEvent());
    }
  }

  Future<void> _refresh() async {
    context.read<PollsBloc>().add(OnRefreshPollsEvent());
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _onVote(int pollId, int choiceId) {
    // Check login before voting
    if (!_isLoggedIn) {
      _showLoginRequired();
      return;
    }

    // Find the poll and check if it's still open
    final state = context.read<PollsBloc>().state;
    if (state is PollsLoaded) {
      final poll = state.polls.firstWhere(
        (p) => p.id == pollId,
        orElse: () => state.polls.first,
      );
      if (poll.isClosed || poll.isExpired) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'هذا الاستطلاع مغلق',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        return;
      }
    }

    context.read<PollsBloc>().add(
      OnVoteEvent(pollId: pollId, choiceId: choiceId),
    );
  }

  void _showLoginRequired() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسجيل الدخول مطلوب', textAlign: TextAlign.center),
        content: const Text(
          'يرجى تسجيل الدخول للتصويت في الاستطلاعات',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(context, routeFrave(page: const LoginScreen()));
            },
            style: FilledButton.styleFrom(
              backgroundColor: ColorsFrave.primaryColor,
            ),
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return const Center(
        child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
      );
    }

    return BlocConsumer<PollsBloc, PollsState>(
      listener: _blocListener,
      builder: (context, state) {
        if (state is PollsLoading) {
          return const Center(
            child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
          );
        }

        if (state is PollsFailure) {
          return _ErrorView(error: state.error, onRetry: _refresh);
        }

        if (state is PollsLoaded) {
          return _PollsListView(
            state: state,
            scrollController: _scrollController,
            onRefresh: _refresh,
            onVote: _onVote,
            isLoggedIn: _isLoggedIn,
          );
        }

        if (state is PollsVoting) {
          return _PollsListView(
            state: state.previousState,
            scrollController: _scrollController,
            onRefresh: _refresh,
            onVote: _onVote,
            isLoggedIn: _isLoggedIn,
            votingPollId: state.pollId,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _blocListener(BuildContext context, PollsState state) {
    if (state is PollsVoteSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تم التصويت بنجاح', textAlign: TextAlign.center),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }

    if (state is PollsVoteFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.error, textAlign: TextAlign.center),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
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
              text: 'حدث خطأ أثناء تحميل الاستطلاعات',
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
// Polls List View
// ─────────────────────────────────────────────────────────────────────────────

class _PollsListView extends StatelessWidget {
  final PollsLoaded state;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final void Function(int pollId, int choiceId) onVote;
  final bool isLoggedIn;
  final int? votingPollId;

  const _PollsListView({
    required this.state,
    required this.scrollController,
    required this.onRefresh,
    required this.onVote,
    required this.isLoggedIn,
    this.votingPollId,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: ColorsFrave.primaryColor,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        itemCount: _calculateItemCount(),
        itemBuilder: (context, index) => _buildItem(index),
      ),
    );
  }

  int _calculateItemCount() {
    return 1 + (state.isEmpty ? 1 : state.polls.length + 1);
  }

  Widget _buildItem(int index) {
    if (index == 0) return const _PollsHeader();
    if (state.isEmpty && index == 1) return const _EmptyPollsView();

    final pollIndex = index - 1;
    if (pollIndex < state.polls.length) {
      final poll = state.polls[pollIndex];
      return _PollCard(
        poll: poll,
        onVote: (choiceId) => onVote(poll.id, choiceId),
        isVoting: votingPollId == poll.id,
        isLoggedIn: isLoggedIn,
      );
    }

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

    if (state.hasReachedMax && state.polls.isNotEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: TextCustom(
            text: 'لا توجد استطلاعات إضافية',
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
// Polls Header
// ─────────────────────────────────────────────────────────────────────────────

class _PollsHeader extends StatelessWidget {
  const _PollsHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorsFrave.primaryColor.withOpacity(.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.poll_outlined,
              color: ColorsFrave.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextCustom(
                text: 'الاستطلاعات',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.textPrimary,
              ),
              SizedBox(height: 2),
              TextCustom(
                text: 'شارك برأيك في استطلاعات الرأي',
                fontSize: 13,
                color: ColorsFrave.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty Polls View
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyPollsView extends StatelessWidget {
  const _EmptyPollsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.poll_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const TextCustom(
              text: 'لا توجد استطلاعات حالياً',
              fontSize: 18,
              color: ColorsFrave.textSecondary,
            ),
            const SizedBox(height: 8),
            const TextCustom(
              text: 'ترقب استطلاعات جديدة قريباً',
              fontSize: 14,
              color: ColorsFrave.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Poll Card
// ─────────────────────────────────────────────────────────────────────────────

class _PollCard extends StatefulWidget {
  final Poll poll;
  final void Function(int choiceId) onVote;
  final bool isVoting;
  final bool isLoggedIn;

  const _PollCard({
    required this.poll,
    required this.onVote,
    required this.isVoting,
    required this.isLoggedIn,
  });

  @override
  State<_PollCard> createState() => _PollCardState();
}

class _PollCardState extends State<_PollCard> {
  int? _selectedChoiceId;

  Poll get poll => widget.poll;
  bool get hasVoted => poll.userVoted;
  bool get showResults => hasVoted || poll.isClosed;

  /// User can always select choices unless they already voted
  bool get canSelectChoice => !hasVoted && !widget.isVoting;

  @override
  Widget build(BuildContext context) {
    // Debug print to check poll status
    debugPrint(
      'Poll ${poll.id}: isOpen=${poll.isOpen}, status=${poll.status}, isActive=${poll.isActive}, hasVoted=$hasVoted',
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.shadowDark.withOpacity(.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildQuestion(),
          _buildChoices(),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: TextCustom(
              text: poll.title,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
            ),
          ),
          _StatusBadge(poll: poll),
        ],
      ),
    );
  }

  Widget _buildQuestion() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextCustom(
            text: poll.question,
            fontSize: 15,
            color: ColorsFrave.textSecondary,
          ),
          if (poll.description != null && poll.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextCustom(
              text: poll.description!,
              fontSize: 13,
              color: ColorsFrave.textTertiary,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChoices() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: poll.choices.map((choice) {
          final isSelected = _selectedChoiceId == choice.id;
          final isUserChoice = poll.userChoiceId == choice.id;

          return _ChoiceItem(
            choice: choice,
            showResults: showResults,
            isSelected: isSelected,
            isUserChoice: isUserChoice,
            isVoting: widget.isVoting && isSelected,
            canSelect: canSelectChoice,
            onTap: () {
              if (canSelectChoice) {
                setState(() => _selectedChoiceId = choice.id);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Show "voted" badge if user has voted
          if (hasVoted) const _VotedBadge(),

          const Spacer(),

          // Show vote button if choice is selected and poll is open
          if (!hasVoted && !poll.isClosed && _selectedChoiceId != null)
            FilledButton(
              onPressed: widget.isVoting
                  ? null
                  : () => widget.onVote(_selectedChoiceId!),
              style: FilledButton.styleFrom(
                backgroundColor: ColorsFrave.primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: widget.isVoting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const TextCustom(
                      text: 'تصويت',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Supporting Widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final Poll poll;

  const _StatusBadge({required this.poll});

  @override
  Widget build(BuildContext context) {
    final (text, color) = _getStatusInfo();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(.3)),
      ),
      child: TextCustom(
        text: text,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }

  (String, Color) _getStatusInfo() {
    if (poll.isClosed) return ('مغلق', Colors.grey);
    if (poll.isExpired) return ('منتهي', Colors.orange);
    if (poll.isOpen) return ('مفتوح', Colors.green);
    return ('مغلق', Colors.grey);
  }
}

class _VotedBadge extends StatelessWidget {
  const _VotedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.green[700]),
          const SizedBox(width: 4),
          TextCustom(
            text: 'تم التصويت',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.green[700]!,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Choice Item
// ─────────────────────────────────────────────────────────────────────────────

class _ChoiceItem extends StatelessWidget {
  final PollChoice choice;
  final bool showResults;
  final bool isSelected;
  final bool isUserChoice;
  final bool isVoting;
  final bool canSelect;
  final VoidCallback onTap;

  const _ChoiceItem({
    required this.choice,
    required this.showResults,
    required this.isSelected,
    required this.isUserChoice,
    required this.isVoting,
    required this.canSelect,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: canSelect ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _borderColor,
                width: isSelected || isUserChoice ? 2 : 1,
              ),
            ),
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _buildLeadingWidget(),
          const SizedBox(width: 12),
          Expanded(
            child: TextCustom(
              text: choice.text,
              fontSize: 14,
              fontWeight: isSelected || isUserChoice
                  ? FontWeight.w600
                  : FontWeight.normal,
              color: ColorsFrave.textPrimary,
            ),
          ),
          if (isVoting)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorsFrave.primaryColor,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLeadingWidget() {
    if (!showResults) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? ColorsFrave.primaryColor
                : ColorsFrave.textTertiary,
            width: 2,
          ),
          color: isSelected ? ColorsFrave.primaryColor : Colors.transparent,
        ),
        child: isSelected
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      );
    }

    if (isUserChoice) {
      return const Icon(
        Icons.check_circle,
        size: 22,
        color: ColorsFrave.primaryColor,
      );
    }

    return const SizedBox(width: 22);
  }

  Color get _backgroundColor {
    if (isSelected) return ColorsFrave.primaryColor.withOpacity(.05);
    return Colors.transparent;
  }

  Color get _borderColor {
    if (isSelected || isUserChoice) return ColorsFrave.primaryColor;
    return ColorsFrave.primaryColor.withOpacity(.15);
  }
}
