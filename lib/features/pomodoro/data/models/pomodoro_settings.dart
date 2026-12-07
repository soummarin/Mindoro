class PomodoroSettings {
  const PomodoroSettings({
    required this.userId,
    required this.focusMinutes,
    required this.breakMinutes,
    required this.sessionsPerLongBreak,
    required this.alarmSound,
  });

  final String userId;
  final int focusMinutes;
  final int breakMinutes;

  /// After this many completed focus phases, insert a long break (15 min).
  final int sessionsPerLongBreak;

  final String alarmSound;

  factory PomodoroSettings.fromMap(Map<String, dynamic> map) {
    return PomodoroSettings(
      userId: map['user_id'] as String,
      focusMinutes: map['focus_time'] as int? ?? 25,
      breakMinutes: map['break_time'] as int? ?? 5,
      sessionsPerLongBreak: map['sessions'] as int? ?? 4,
      alarmSound: map['alarm_sound'] as String? ?? 'bell',
    );
  }

  Map<String, dynamic> toUpsertMap() {
    return {
      'user_id': userId,
      'focus_time': focusMinutes,
      'break_time': breakMinutes,
      'sessions': sessionsPerLongBreak,
      'alarm_sound': alarmSound,
    };
  }
}
