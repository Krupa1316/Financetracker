import 'user.dart';

class Group {
  final String id;
  final String name;
  final String createdBy;
  final DateTime createdAt;

  Group({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.createdAt,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      createdBy: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class GroupMember {
  final String id;
  final String groupId;
  final String userId;
  final DateTime joinedAt;
  final UserModel? user;

  GroupMember({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.joinedAt,
    this.user,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: json['id'],
      groupId: json['group_id'],
      userId: json['user_id'],
      joinedAt: DateTime.parse(json['joined_at']),
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}

class GroupGoal {
  final String id;
  final String groupId;
  final String userId;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final int priorityLevel;
  final DateTime createdAt;
  final UserModel? creator;

  GroupGoal({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.priorityLevel,
    required this.createdAt,
    this.creator,
  });

  factory GroupGoal.fromJson(Map<String, dynamic> json) {
    return GroupGoal(
      id: json['id'],
      groupId: json['group_id'],
      userId: json['user_id'],
      title: json['title'],
      targetAmount: double.parse(json['target_amount'].toString()),
      currentAmount: double.parse(json['current_amount'].toString()),
      priorityLevel: json['priority_level'],
      createdAt: DateTime.parse(json['created_at']),
      creator: json['creator'] != null ? UserModel.fromJson(json['creator']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'user_id': userId,
      'title': title,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'priority_level': priorityLevel,
      'created_at': createdAt.toIso8601String(),
    };
  }

  double get progress => targetAmount > 0 ? currentAmount / targetAmount : 0;
  
  String get priorityText {
    switch (priorityLevel) {
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Low';
    }
  }
}