enum CourtReservationSeason { high, low }

enum CourtPlayType { singles, doubles, ballMachine }

enum CourtTimeSlot { primeTime, peakTime, afternoon }

enum CourtBookingLeadTime { oneDayPrior, twoDaysPrior }

class CourtReservationRule {
  const CourtReservationRule({
    required this.season,
    required this.playType,
    required this.timeSlot,
    required this.leadTime,
    required this.callInMinutes,
    this.maxGuests,
  });

  final CourtReservationSeason season;
  final CourtPlayType playType;
  final CourtTimeSlot timeSlot;
  final CourtBookingLeadTime leadTime;
  final int callInMinutes;

  /// Null means the source chart did not list a guest restriction.
  final int? maxGuests;

  String get callInTimeLabel => _formatMinutes(callInMinutes);

  String get leadTimeLabel {
    return switch (leadTime) {
      CourtBookingLeadTime.oneDayPrior => 'One Day Prior',
      CourtBookingLeadTime.twoDaysPrior => 'Two Days Prior',
    };
  }

  String get guestLabel {
    final guests = maxGuests;
    if (guests == null) {
      return 'No guest restriction listed';
    }
    if (guests == 0) {
      return 'No Guests';
    }
    if (guests == 1) {
      return 'One Guest';
    }
    return 'Up to $guests Guests';
  }

  String get summary =>
      '$leadTimeLabel, call in: $callInTimeLabel, $guestLabel';
}

class CourtReservationRules {
  const CourtReservationRules._();

  static const int sevenFortyAm = (7 * 60) + 40;
  static const int sevenFiftyAm = (7 * 60) + 50;

  static const List<CourtReservationRule> all = [
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFortyAm,
      maxGuests: 2,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
      maxGuests: 3,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFiftyAm,
      maxGuests: 0,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
      maxGuests: 1,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFiftyAm,
      maxGuests: 2,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
      maxGuests: 3,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFortyAm,
      maxGuests: 2,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
      maxGuests: 3,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFiftyAm,
      maxGuests: 2,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
      maxGuests: 3,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.doubles,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFiftyAm,
      maxGuests: 3,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.singles,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.singles,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.singles,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.singles,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFortyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.singles,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFiftyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.singles,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.twoDaysPrior,
      callInMinutes: sevenFiftyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.ballMachine,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.ballMachine,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.high,
      playType: CourtPlayType.ballMachine,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.ballMachine,
      timeSlot: CourtTimeSlot.primeTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFortyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.ballMachine,
      timeSlot: CourtTimeSlot.peakTime,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
    ),
    CourtReservationRule(
      season: CourtReservationSeason.low,
      playType: CourtPlayType.ballMachine,
      timeSlot: CourtTimeSlot.afternoon,
      leadTime: CourtBookingLeadTime.oneDayPrior,
      callInMinutes: sevenFiftyAm,
    ),
  ];

  static CourtReservationSeason seasonForDate(DateTime date) {
    if (date.month >= DateTime.november || date.month <= DateTime.april) {
      return CourtReservationSeason.high;
    }
    return CourtReservationSeason.low;
  }

  static CourtTimeSlot timeSlotForStartMinutes(int startMinutes) {
    final timeSlot = tryTimeSlotForStartMinutes(startMinutes);
    if (timeSlot != null) {
      return timeSlot;
    }

    throw ArgumentError.value(
      startMinutes,
      'startMinutes',
      'Unsupported court start time',
    );
  }

  static CourtTimeSlot? tryTimeSlotForStartMinutes(int startMinutes) {
    if (startMinutes == 8 * 60) {
      return CourtTimeSlot.primeTime;
    }
    if (startMinutes == (9 * 60) + 30 || startMinutes == 11 * 60) {
      return CourtTimeSlot.peakTime;
    }
    if (startMinutes >= (12 * 60) + 30) {
      return CourtTimeSlot.afternoon;
    }

    return null;
  }

  static int leadTimeDays(CourtBookingLeadTime leadTime) {
    return switch (leadTime) {
      CourtBookingLeadTime.oneDayPrior => 1,
      CourtBookingLeadTime.twoDaysPrior => 2,
    };
  }

  static int daysUntilPlay({
    required DateTime bookingDate,
    required DateTime playDate,
  }) {
    return _dateOnly(playDate).difference(_dateOnly(bookingDate)).inDays;
  }

  static bool isCallInOpen({
    required CourtReservationRule rule,
    required DateTime bookingDateTime,
  }) {
    final minutesAfterMidnight =
        (bookingDateTime.hour * 60) + bookingDateTime.minute;
    return minutesAfterMidnight >= rule.callInMinutes;
  }

  static List<CourtReservationRule> findRules({
    required DateTime playDate,
    required CourtPlayType playType,
    required CourtTimeSlot timeSlot,
  }) {
    final season = seasonForDate(playDate);
    return all
        .where(
          (rule) =>
              rule.season == season &&
              rule.playType == playType &&
              rule.timeSlot == timeSlot,
        )
        .toList(growable: false);
  }

  static CourtReservationRule? findRule({
    required DateTime playDate,
    required CourtPlayType playType,
    required CourtTimeSlot timeSlot,
    required CourtBookingLeadTime leadTime,
  }) {
    for (final rule in findRules(
      playDate: playDate,
      playType: playType,
      timeSlot: timeSlot,
    )) {
      if (rule.leadTime == leadTime) {
        return rule;
      }
    }
    return null;
  }

  static CourtReservationRule? findRuleForBookingDate({
    required DateTime bookingDate,
    required DateTime playDate,
    required CourtPlayType playType,
    required CourtTimeSlot timeSlot,
  }) {
    final daysAhead = daysUntilPlay(
      bookingDate: bookingDate,
      playDate: playDate,
    );
    if (daysAhead < 0) {
      return null;
    }

    final eligibleRules =
        findRules(
            playDate: playDate,
            playType: playType,
            timeSlot: timeSlot,
          ).where((rule) => leadTimeDays(rule.leadTime) >= daysAhead).toList()
          ..sort(
            (first, second) => leadTimeDays(
              first.leadTime,
            ).compareTo(leadTimeDays(second.leadTime)),
          );

    return eligibleRules.isEmpty ? null : eligibleRules.first;
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _formatMinutes(int minutes) {
  final hour = minutes ~/ 60;
  final minute = minutes % 60;
  final period = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  return '$hour12:${minute.toString().padLeft(2, '0')} $period';
}
