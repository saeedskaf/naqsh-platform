class UnreadCountResponse {
  final int totalUnread;
  final UnreadByCategory unreadByCategory;

  UnreadCountResponse({
    required this.totalUnread,
    required this.unreadByCategory,
  });

  factory UnreadCountResponse.fromJson(Map<String, dynamic> json) {
    return UnreadCountResponse(
      totalUnread: json['total_unread'] ?? 0,
      unreadByCategory: UnreadByCategory.fromJson(
        json['unread_by_category'] ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_unread': totalUnread,
      'unread_by_category': unreadByCategory.toJson(),
    };
  }
}

class UnreadByCategory {
  final int ads;
  final int articles;
  final int jobs;
  final int volunteer;
  final int activities;
  final int training;

  UnreadByCategory({
    required this.ads,
    required this.articles,
    required this.jobs,
    required this.volunteer,
    required this.activities,
    required this.training,
  });

  factory UnreadByCategory.fromJson(Map<String, dynamic> json) {
    return UnreadByCategory(
      ads: json['ads'] ?? 0,
      articles: json['articles'] ?? 0,
      jobs: json['jobs'] ?? 0,
      volunteer: json['volunteer'] ?? 0,
      activities: json['activities'] ?? 0,
      training: json['training'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ads': ads,
      'articles': articles,
      'jobs': jobs,
      'volunteer': volunteer,
      'activities': activities,
      'training': training,
    };
  }

  // Helper method to get count by category type
  int getCountByType(String type) {
    switch (type) {
      case 'ads':
        return ads;
      case 'articles':
        return articles;
      case 'jobs':
        return jobs;
      case 'volunteer':
        return volunteer;
      case 'activities':
        return activities;
      case 'training':
        return training;
      default:
        return 0;
    }
  }
}
