class WishlistItem {
  final String id;
  final String userId;
  final String title;
  final String description;
  final double estimatedPrice;
  final String category;
  final int priorityLevel;
  final DateTime? targetDate;
  final String? imageUrl;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;

  WishlistItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.estimatedPrice,
    required this.category,
    required this.priorityLevel,
    this.targetDate,
    this.imageUrl,
    required this.isCompleted,
    this.completedAt,
    required this.createdAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      description: json['description'] ?? '',
      estimatedPrice: double.parse(json['estimated_price'].toString()),
      category: json['category'],
      priorityLevel: json['priority_level'],
      targetDate: json['target_date'] != null 
          ? DateTime.parse(json['target_date']) 
          : null,
      imageUrl: json['image_url'],
      isCompleted: json['is_completed'] ?? false,
      completedAt: json['completed_at'] != null 
          ? DateTime.parse(json['completed_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final json = {
      'user_id': userId,
      'title': title,
      'description': description,
      'estimated_price': estimatedPrice,
      'category': category,
      'priority_level': priorityLevel,
      'target_date': targetDate?.toIso8601String().split('T')[0],
      'image_url': imageUrl,
      'is_completed': isCompleted,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
    
    // Only include ID if it's not empty (for updates)
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }

  String get priorityText {
    switch (priorityLevel) {
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Medium';
    }
  }

  WishlistItem copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    double? estimatedPrice,
    String? category,
    int? priorityLevel,
    DateTime? targetDate,
    String? imageUrl,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      category: category ?? this.category,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      targetDate: targetDate ?? this.targetDate,
      imageUrl: imageUrl ?? this.imageUrl,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}