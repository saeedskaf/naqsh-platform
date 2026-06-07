// ─────────────────────────────────────────────────────────────────────────────
// Notification Response
// ─────────────────────────────────────────────────────────────────────────────

class NotificationResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<UserNotification> results;

  const NotificationResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results:
          (json['results'] as List<dynamic>?)
              ?.map((e) => UserNotification.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'next': next,
    'previous': previous,
    'results': results.map((e) => e.toJson()).toList(),
  };

  NotificationResponse copyWith({
    int? count,
    String? next,
    String? previous,
    List<UserNotification>? results,
  }) {
    return NotificationResponse(
      count: count ?? this.count,
      next: next ?? this.next,
      previous: previous ?? this.previous,
      results: results ?? this.results,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// User Notification
// ─────────────────────────────────────────────────────────────────────────────

class UserNotification {
  final int id;
  final int postId;
  final String postTitle;
  final String postCategory;
  final String title;
  final String body;
  final String status;
  final String? actionUrl;
  final DateTime createdAt;
  final DateTime? readAt;

  const UserNotification({
    required this.id,
    required this.postId,
    required this.postTitle,
    required this.postCategory,
    required this.title,
    required this.body,
    required this.status,
    this.actionUrl,
    required this.createdAt,
    this.readAt,
  });

  bool get isUnread => status == 'unread';
  bool get isRead => status == 'read';

  factory UserNotification.fromJson(Map<String, dynamic> json) {
    return UserNotification(
      id: json['id'] ?? 0,
      postId: json['post_id'] ?? 0,
      postTitle: json['post_title'] ?? '',
      postCategory: json['post_category'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      status: json['status'] ?? 'unread',
      actionUrl: json['action_url'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'post_id': postId,
    'post_title': postTitle,
    'post_category': postCategory,
    'title': title,
    'body': body,
    'status': status,
    'action_url': actionUrl,
    'created_at': createdAt.toIso8601String(),
    'read_at': readAt?.toIso8601String(),
  };

  UserNotification copyWith({
    int? id,
    int? postId,
    String? postTitle,
    String? postCategory,
    String? title,
    String? body,
    String? status,
    String? actionUrl,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return UserNotification(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      postTitle: postTitle ?? this.postTitle,
      postCategory: postCategory ?? this.postCategory,
      title: title ?? this.title,
      body: body ?? this.body,
      status: status ?? this.status,
      actionUrl: actionUrl ?? this.actionUrl,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  /// Create a copy marked as read
  UserNotification markAsRead() {
    return copyWith(status: 'read', readAt: DateTime.now());
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserNotification &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
