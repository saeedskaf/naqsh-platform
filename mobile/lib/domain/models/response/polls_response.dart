// ─────────────────────────────────────────────────────────────────────────────
// Polls Response
// ─────────────────────────────────────────────────────────────────────────────

class PollsResponse {
  final int count;
  final String? next;
  final String? previous;
  final int currentPage;
  final int totalPages;
  final List<Poll> results;

  const PollsResponse({
    required this.count,
    this.next,
    this.previous,
    required this.currentPage,
    required this.totalPages,
    required this.results,
  });

  factory PollsResponse.fromJson(Map<String, dynamic> json) {
    return PollsResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      currentPage: json['current_page'] ?? 1,
      totalPages: json['total_pages'] ?? 1,
      results:
          (json['results'] as List<dynamic>?)
              ?.map((e) => Poll.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'next': next,
    'previous': previous,
    'current_page': currentPage,
    'total_pages': totalPages,
    'results': results.map((e) => e.toJson()).toList(),
  };

  PollsResponse copyWith({
    int? count,
    String? next,
    String? previous,
    int? currentPage,
    int? totalPages,
    List<Poll>? results,
  }) {
    return PollsResponse(
      count: count ?? this.count,
      next: next ?? this.next,
      previous: previous ?? this.previous,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      results: results ?? this.results,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Poll
// ─────────────────────────────────────────────────────────────────────────────

enum PollStatus { active, closed, draft }

class Poll {
  final int id;
  final String title;
  final String question;
  final String? description;
  final String status;
  final bool allowMultipleChoices;
  final DateTime? endDate;
  final bool isActive;
  final bool isPublished;
  final int views;
  final int totalVotes;
  final List<PollChoice> choices;
  final bool userVoted;
  final int? userChoiceId;
  final String authorName;
  final String authorCompany;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String slug;

  const Poll({
    required this.id,
    required this.title,
    required this.question,
    this.description,
    required this.status,
    required this.allowMultipleChoices,
    this.endDate,
    required this.isActive,
    required this.isPublished,
    required this.views,
    required this.totalVotes,
    required this.choices,
    required this.userVoted,
    this.userChoiceId,
    required this.authorName,
    required this.authorCompany,
    required this.createdAt,
    required this.updatedAt,
    required this.slug,
  });

  /// Check if poll is currently open for voting
  bool get isOpen {
    // Check if poll is closed or expired first
    if (isClosed || isExpired) return false;
    // Poll is open if status is 'open' or 'active', or if isActive is true
    return status == 'open' || status == 'active' || isActive;
  }

  /// Check if poll has expired
  bool get isExpired => endDate != null && DateTime.now().isAfter(endDate!);

  /// Check if poll is closed
  bool get isClosed => status == 'closed' || status == 'draft';

  /// Check if user can vote (for logged in users)
  bool get canVote => isOpen && !userVoted;

  /// Get the choice user voted for
  PollChoice? get userChoice {
    if (userChoiceId == null) return null;
    try {
      return choices.firstWhere((c) => c.id == userChoiceId);
    } catch (_) {
      return null;
    }
  }

  factory Poll.fromJson(Map<String, dynamic> json) {
    return Poll(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      question: json['question'] ?? '',
      description: json['description'],
      status: json['status'] ?? 'draft',
      allowMultipleChoices: json['allow_multiple_choices'] ?? false,
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date'])
          : null,
      isActive: _parseBool(json['is_active']),
      isPublished: json['is_published'] ?? false,
      views: json['views'] ?? 0,
      totalVotes: _parseInt(json['total_votes']),
      choices:
          (json['choices'] as List<dynamic>?)
              ?.map((e) => PollChoice.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      userVoted: _parseBool(json['user_voted']),
      userChoiceId: _parseNullableInt(json['user_choice_id']),
      authorName: json['author_name'] ?? '',
      authorCompany: json['author_company'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      slug: json['slug'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'question': question,
    'description': description,
    'status': status,
    'allow_multiple_choices': allowMultipleChoices,
    'end_date': endDate?.toIso8601String(),
    'is_active': isActive,
    'is_published': isPublished,
    'views': views,
    'total_votes': totalVotes,
    'choices': choices.map((e) => e.toJson()).toList(),
    'user_voted': userVoted,
    'user_choice_id': userChoiceId,
    'author_name': authorName,
    'author_company': authorCompany,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'slug': slug,
  };

  Poll copyWith({
    int? id,
    String? title,
    String? question,
    String? description,
    String? status,
    bool? allowMultipleChoices,
    DateTime? endDate,
    bool? isActive,
    bool? isPublished,
    int? views,
    int? totalVotes,
    List<PollChoice>? choices,
    bool? userVoted,
    int? userChoiceId,
    String? authorName,
    String? authorCompany,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? slug,
  }) {
    return Poll(
      id: id ?? this.id,
      title: title ?? this.title,
      question: question ?? this.question,
      description: description ?? this.description,
      status: status ?? this.status,
      allowMultipleChoices: allowMultipleChoices ?? this.allowMultipleChoices,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      isPublished: isPublished ?? this.isPublished,
      views: views ?? this.views,
      totalVotes: totalVotes ?? this.totalVotes,
      choices: choices ?? this.choices,
      userVoted: userVoted ?? this.userVoted,
      userChoiceId: userChoiceId ?? this.userChoiceId,
      authorName: authorName ?? this.authorName,
      authorCompany: authorCompany ?? this.authorCompany,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      slug: slug ?? this.slug,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Poll && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─────────────────────────────────────────────────────────────────────────────
// Poll Choice
// ─────────────────────────────────────────────────────────────────────────────

class PollChoice {
  final int id;
  final String text;
  final int order;
  final int voteCount;
  final double votePercentage;

  const PollChoice({
    required this.id,
    required this.text,
    required this.order,
    required this.voteCount,
    required this.votePercentage,
  });

  factory PollChoice.fromJson(Map<String, dynamic> json) {
    return PollChoice(
      id: json['id'] ?? 0,
      text: json['text'] ?? '',
      order: json['order'] ?? 0,
      voteCount: _parseInt(json['vote_count']),
      votePercentage: _parseDouble(json['vote_percentage']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'order': order,
    'vote_count': voteCount,
    'vote_percentage': votePercentage,
  };

  PollChoice copyWith({
    int? id,
    String? text,
    int? order,
    int? voteCount,
    double? votePercentage,
  }) {
    return PollChoice(
      id: id ?? this.id,
      text: text ?? this.text,
      order: order ?? this.order,
      voteCount: voteCount ?? this.voteCount,
      votePercentage: votePercentage ?? this.votePercentage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PollChoice && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─────────────────────────────────────────────────────────────────────────────
// Parsing Helpers
// ─────────────────────────────────────────────────────────────────────────────

bool _parseBool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return false;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _parseNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
