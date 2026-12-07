class TaskItem {
  const TaskItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.completed,
    this.expectedRounds = 1,
    this.completedRounds = 0,
    this.colorHex,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final bool completed;
  final int expectedRounds;
  final int completedRounds;
  final String? colorHex;
  final DateTime createdAt;

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      completed: map['completed'] as bool? ?? false,
      expectedRounds: map['expected_rounds'] as int? ?? 1,
      completedRounds: map['completed_rounds'] as int? ?? 0,
      colorHex: map['color_hex'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'completed': completed,
      'expected_rounds': expectedRounds,
      'completed_rounds': completedRounds,
      'color_hex': colorHex,
      'created_at': createdAt.toIso8601String(),
    };
  }

  TaskItem copyWith({
    String? id,
    String? userId,
    String? title,
    bool? completed,
    int? expectedRounds,
    int? completedRounds,
    String? colorHex,
    bool clearColor = false,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      expectedRounds: expectedRounds ?? this.expectedRounds,
      completedRounds: completedRounds ?? this.completedRounds,
      colorHex: clearColor ? null : (colorHex ?? this.colorHex),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
