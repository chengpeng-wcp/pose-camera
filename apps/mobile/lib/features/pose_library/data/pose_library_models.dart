class PoseCategory {
  const PoseCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String type;
  final int sortOrder;

  factory PoseCategory.fromJson(Map<String, dynamic> json) {
    return PoseCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }
}

class PoseItem {
  const PoseItem({
    required this.id,
    required this.title,
    required this.description,
    required this.tips,
    required this.level,
    required this.difficulty,
    required this.coverUrl,
    required this.sampleImageUrl,
    required this.peopleCount,
    required this.isFeatured,
    required this.categories,
    this.keypoints,
  });

  final String id;
  final String title;
  final String? description;
  final String? tips;
  final String level;
  final int difficulty;
  final String? coverUrl;
  final String? sampleImageUrl;
  final int peopleCount;
  final bool isFeatured;
  final List<PoseCategory> categories;
  // Normalized [0,1] keypoints list from API. Null for multi-person poses.
  final List<Map<String, dynamic>>? keypoints;

  factory PoseItem.fromJson(Map<String, dynamic> json) {
    final rawKeypoints = json['keypoints'];
    List<Map<String, dynamic>>? keypoints;
    if (rawKeypoints is List) {
      keypoints = rawKeypoints.whereType<Map<String, dynamic>>().toList();
    }

    return PoseItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      tips: json['tips'] as String?,
      level: json['level'] as String? ?? 'basic',
      difficulty: json['difficulty'] as int? ?? 1,
      coverUrl: json['coverUrl'] as String?,
      sampleImageUrl: json['sampleImageUrl'] as String?,
      peopleCount: json['peopleCount'] as int? ?? 1,
      isFeatured: json['isFeatured'] as bool? ?? false,
      categories: ((json['categories'] as List<dynamic>?) ?? const [])
          .map((item) => PoseCategory.fromJson(item as Map<String, dynamic>))
          .toList(),
      keypoints: keypoints,
    );
  }
}
