class SessionDay {
  const SessionDay({
    required this.date,
    required this.completedSessions,
  });

  final String date;
  final int completedSessions;

  factory SessionDay.fromMap(Map<String, dynamic> map) {
    return SessionDay(
      date: map['date'] as String,
      completedSessions: map['completed_sessions'] as int? ?? 0,
    );
  }
}
