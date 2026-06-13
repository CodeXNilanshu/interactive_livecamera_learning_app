class BadgeModel {
  final String id;
  final String name;
  final String emoji;
  final String missionId;
  bool isUnlocked;

  BadgeModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.missionId,
    this.isUnlocked = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'missionId': missionId,
        'isUnlocked': isUnlocked,
      };

  factory BadgeModel.fromJson(Map<String, dynamic> json) => BadgeModel(
        id: json['id'],
        name: json['name'],
        emoji: json['emoji'],
        missionId: json['missionId'],
        isUnlocked: json['isUnlocked'] ?? false,
      );
}

final List<BadgeModel> allBadges = [
  BadgeModel(
    id: 'badge_1',
    name: 'Garden Master',
    emoji: '🌸',
    missionId: 'mission_1',
  ),
  BadgeModel(
    id: 'badge_2',
    name: 'Tech Genius',
    emoji: '🔌',
    missionId: 'mission_2',
  ),
  BadgeModel(
    id: 'badge_3',
    name: 'Food Champion',
    emoji: '🍎',
    missionId: 'mission_3',
  ),
];
