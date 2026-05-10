class RecurrenceRule {
  const RecurrenceRule({
    required this.startDate,
    required this.months,
    required this.weekdays,
  });

  final DateTime startDate;
  final int months;

  /// DateTime weekday values, where Monday is 1 and Sunday is 7.
  final Set<int> weekdays;

  DateTime get endDate => DateTime(
        startDate.year,
        startDate.month + months,
        startDate.day,
      ).subtract(const Duration(days: 1));

  bool appliesTo(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    return !normalized.isBefore(start) &&
        !normalized.isAfter(endDate) &&
        weekdays.contains(date.weekday);
  }
}
