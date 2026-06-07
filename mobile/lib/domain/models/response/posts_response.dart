// ─────────────────────────────────────────────────────────────────────────────
// Posts Response
// ─────────────────────────────────────────────────────────────────────────────

class PostsResponse {
  final int count;
  final String? next;
  final String? previous;
  final int currentPage;
  final int totalPages;
  final List<Post> results;

  const PostsResponse({
    required this.count,
    this.next,
    this.previous,
    required this.currentPage,
    required this.totalPages,
    required this.results,
  });

  factory PostsResponse.fromJson(Map<String, dynamic> json) {
    return PostsResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      currentPage: json['current_page'] ?? 1,
      totalPages: json['total_pages'] ?? 1,
      results:
          (json['results'] as List<dynamic>?)
              ?.map((e) => Post.fromJson(e as Map<String, dynamic>))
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

  PostsResponse copyWith({
    int? count,
    String? next,
    String? previous,
    int? currentPage,
    int? totalPages,
    List<Post>? results,
  }) {
    return PostsResponse(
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
// Post
// ─────────────────────────────────────────────────────────────────────────────

class Post {
  final int id;
  final String title;
  final String shortDescription;
  final String content;
  final String address;
  final String eventDate;
  final String category;
  final String categoryDisplay;
  final String? region;
  final String? regionDisplay;
  final bool isPublished;
  final int views;
  final List<PostImage> images;
  final List<PostVideo> videos;
  final bool isGoldAdvert;
  final bool isRead;
  final String authorName;
  final String authorCompany;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String slug;

  const Post({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.content,
    required this.address,
    required this.eventDate,
    required this.category,
    required this.categoryDisplay,
    this.region,
    this.regionDisplay,
    required this.isPublished,
    required this.views,
    required this.images,
    required this.videos,
    required this.isGoldAdvert,
    required this.isRead,
    required this.authorName,
    required this.authorCompany,
    required this.createdAt,
    required this.updatedAt,
    required this.slug,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      shortDescription: json['short_description'] ?? '',
      content: json['content'] ?? '',
      address: json['address'] ?? '',
      eventDate: json['event_date'] ?? '',
      category: json['category'] ?? '',
      categoryDisplay: json['category_display'] ?? '',
      region: json['region'],
      regionDisplay: json['region_display'],
      isPublished: json['is_published'] ?? false,
      views: json['views'] ?? 0,
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => PostImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      videos:
          (json['videos'] as List<dynamic>?)
              ?.map((e) => PostVideo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isGoldAdvert: json['is_gold_advert'] ?? false,
      isRead: json['is_read'] ?? false,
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
    'short_description': shortDescription,
    'content': content,
    'address': address,
    'event_date': eventDate,
    'category': category,
    'category_display': categoryDisplay,
    'region': region,
    'region_display': regionDisplay,
    'is_published': isPublished,
    'views': views,
    'images': images.map((e) => e.toJson()).toList(),
    'videos': videos.map((e) => e.toJson()).toList(),
    'is_gold_advert': isGoldAdvert,
    'is_read': isRead,
    'author_name': authorName,
    'author_company': authorCompany,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'slug': slug,
  };

  Post copyWith({
    int? id,
    String? title,
    String? shortDescription,
    String? content,
    String? address,
    String? eventDate,
    String? category,
    String? categoryDisplay,
    String? region,
    String? regionDisplay,
    bool? isPublished,
    int? views,
    List<PostImage>? images,
    List<PostVideo>? videos,
    bool? isGoldAdvert,
    bool? isRead,
    String? authorName,
    String? authorCompany,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? slug,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      shortDescription: shortDescription ?? this.shortDescription,
      content: content ?? this.content,
      address: address ?? this.address,
      eventDate: eventDate ?? this.eventDate,
      category: category ?? this.category,
      categoryDisplay: categoryDisplay ?? this.categoryDisplay,
      region: region ?? this.region,
      regionDisplay: regionDisplay ?? this.regionDisplay,
      isPublished: isPublished ?? this.isPublished,
      views: views ?? this.views,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      isGoldAdvert: isGoldAdvert ?? this.isGoldAdvert,
      isRead: isRead ?? this.isRead,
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
      other is Post && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Image
// ─────────────────────────────────────────────────────────────────────────────

class PostImage {
  final int id;
  final String image;
  final String imageUrl;
  final String? imageBase64;
  final int order;

  const PostImage({
    required this.id,
    required this.image,
    required this.imageUrl,
    this.imageBase64,
    required this.order,
  });

  factory PostImage.fromJson(Map<String, dynamic> json) {
    return PostImage(
      id: json['id'] ?? 0,
      image: json['image'] ?? '',
      imageUrl: json['image_url'] ?? '',
      imageBase64: json['image_base64'],
      order: json['order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'image': image,
    'image_url': imageUrl,
    'image_base64': imageBase64,
    'order': order,
  };

  PostImage copyWith({
    int? id,
    String? image,
    String? imageUrl,
    String? imageBase64,
    int? order,
  }) {
    return PostImage(
      id: id ?? this.id,
      image: image ?? this.image,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBase64: imageBase64 ?? this.imageBase64,
      order: order ?? this.order,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Video
// ─────────────────────────────────────────────────────────────────────────────

class PostVideo {
  final int id;
  final String youtubeUrl;
  final String title;
  final String videoId;
  final String embedUrl;
  final String thumbnailUrl;
  final int order;
  final DateTime createdAt;

  const PostVideo({
    required this.id,
    required this.youtubeUrl,
    required this.title,
    required this.videoId,
    required this.embedUrl,
    required this.thumbnailUrl,
    required this.order,
    required this.createdAt,
  });

  factory PostVideo.fromJson(Map<String, dynamic> json) {
    return PostVideo(
      id: json['id'] ?? 0,
      youtubeUrl: json['youtube_url'] ?? '',
      title: json['title'] ?? '',
      videoId: json['video_id'] ?? '',
      embedUrl: json['embed_url'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      order: json['order'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'youtube_url': youtubeUrl,
    'title': title,
    'video_id': videoId,
    'embed_url': embedUrl,
    'thumbnail_url': thumbnailUrl,
    'order': order,
    'created_at': createdAt.toIso8601String(),
  };

  PostVideo copyWith({
    int? id,
    String? youtubeUrl,
    String? title,
    String? videoId,
    String? embedUrl,
    String? thumbnailUrl,
    int? order,
    DateTime? createdAt,
  }) {
    return PostVideo(
      id: id ?? this.id,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      title: title ?? this.title,
      videoId: videoId ?? this.videoId,
      embedUrl: embedUrl ?? this.embedUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
