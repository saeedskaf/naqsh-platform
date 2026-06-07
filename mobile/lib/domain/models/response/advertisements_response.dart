class Advertisement {
  final int id;
  final String text;
  final bool isActive;
  final int? postId;
  final DateTime? updatedAt;

  const Advertisement({
    required this.id,
    required this.text,
    required this.isActive,
    this.postId,
    this.updatedAt,
  });

  factory Advertisement.fromJson(Map<String, dynamic> json) {
    return Advertisement(
      id: (json['id'] as num?)?.toInt() ?? 0,
      text: (json['text'] ?? '').toString(),
      isActive:
          json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'] == '1',
      postId: (json['post'] as num?)?.toInt(),
      updatedAt:
          json['updated_at'] == null || json['updated_at'].toString().isEmpty
          ? null
          : DateTime.tryParse(json['updated_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'is_active': isActive,
    'post': postId,
    'updated_at': updatedAt?.toIso8601String(),
  };

  Advertisement copyWith({
    int? id,
    String? text,
    bool? isActive,
    int? postId,
    DateTime? updatedAt,
  }) {
    return Advertisement(
      id: id ?? this.id,
      text: text ?? this.text,
      isActive: isActive ?? this.isActive,
      postId: postId ?? this.postId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
