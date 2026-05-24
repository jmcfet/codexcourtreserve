import 'package:flutter_test/flutter_test.dart';
import 'package:mycourt/models/court_reservation_rule.dart';

void main() {
  group('CourtReservationRules', () {
    test('detects high and low season date boundaries', () {
      expect(
        CourtReservationRules.seasonForDate(DateTime(2026, 4, 30)),
        CourtReservationSeason.high,
      );
      expect(
        CourtReservationRules.seasonForDate(DateTime(2026, 5, 1)),
        CourtReservationSeason.low,
      );
      expect(
        CourtReservationRules.seasonForDate(DateTime(2026, 10, 31)),
        CourtReservationSeason.low,
      );
      expect(
        CourtReservationRules.seasonForDate(DateTime(2026, 11, 1)),
        CourtReservationSeason.high,
      );
    });

    test('maps start minutes to chart time slots', () {
      expect(
        CourtReservationRules.timeSlotForStartMinutes(8 * 60),
        CourtTimeSlot.primeTime,
      );
      expect(
        CourtReservationRules.timeSlotForStartMinutes((9 * 60) + 30),
        CourtTimeSlot.peakTime,
      );
      expect(
        CourtReservationRules.timeSlotForStartMinutes(11 * 60),
        CourtTimeSlot.peakTime,
      );
      expect(
        CourtReservationRules.timeSlotForStartMinutes((12 * 60) + 30),
        CourtTimeSlot.afternoon,
      );
    });

    test('returns high season doubles peak guest restrictions', () {
      final twoDaysPrior = CourtReservationRules.findRule(
        playDate: DateTime(2026, 1, 15),
        playType: CourtPlayType.doubles,
        timeSlot: CourtTimeSlot.peakTime,
        leadTime: CourtBookingLeadTime.twoDaysPrior,
      );
      final oneDayPrior = CourtReservationRules.findRule(
        playDate: DateTime(2026, 1, 15),
        playType: CourtPlayType.doubles,
        timeSlot: CourtTimeSlot.peakTime,
        leadTime: CourtBookingLeadTime.oneDayPrior,
      );

      expect(twoDaysPrior?.callInTimeLabel, '7:50 AM');
      expect(twoDaysPrior?.maxGuests, 0);
      expect(twoDaysPrior?.guestLabel, 'No Guests');
      expect(oneDayPrior?.callInTimeLabel, '7:40 AM');
      expect(oneDayPrior?.maxGuests, 1);
    });

    test('returns low season singles afternoon as two days prior', () {
      final rule = CourtReservationRules.findRule(
        playDate: DateTime(2026, 7, 1),
        playType: CourtPlayType.singles,
        timeSlot: CourtTimeSlot.afternoon,
        leadTime: CourtBookingLeadTime.twoDaysPrior,
      );

      expect(rule?.callInTimeLabel, '7:50 AM');
      expect(rule?.maxGuests, isNull);
    });

    test('treats lead time as the latest date that can be booked', () {
      final rule = CourtReservationRules.findRuleForBookingDate(
        bookingDate: DateTime(2026, 1, 14),
        playDate: DateTime(2026, 1, 16),
        playType: CourtPlayType.doubles,
        timeSlot: CourtTimeSlot.primeTime,
      );

      expect(rule?.leadTime, CourtBookingLeadTime.twoDaysPrior);
      expect(rule?.callInTimeLabel, '7:40 AM');
      expect(rule?.maxGuests, 2);
    });

    test('uses the one day rule when the play date is tomorrow', () {
      final rule = CourtReservationRules.findRuleForBookingDate(
        bookingDate: DateTime(2026, 1, 15),
        playDate: DateTime(2026, 1, 16),
        playType: CourtPlayType.doubles,
        timeSlot: CourtTimeSlot.peakTime,
      );

      expect(rule?.leadTime, CourtBookingLeadTime.oneDayPrior);
      expect(rule?.callInTimeLabel, '7:40 AM');
      expect(rule?.maxGuests, 1);
    });

    test('does not allow dates beyond the maximum lead time', () {
      final rule = CourtReservationRules.findRuleForBookingDate(
        bookingDate: DateTime(2026, 1, 13),
        playDate: DateTime(2026, 1, 16),
        playType: CourtPlayType.doubles,
        timeSlot: CourtTimeSlot.primeTime,
      );

      expect(rule, isNull);
    });
    test('uses one day prior ball machine rules in both seasons', () {
      final highSeasonRule = CourtReservationRules.findRule(
        playDate: DateTime(2026, 1, 1),
        playType: CourtPlayType.ballMachine,
        timeSlot: CourtTimeSlot.primeTime,
        leadTime: CourtBookingLeadTime.oneDayPrior,
      );
      final lowSeasonRule = CourtReservationRules.findRule(
        playDate: DateTime(2026, 8, 1),
        playType: CourtPlayType.ballMachine,
        timeSlot: CourtTimeSlot.primeTime,
        leadTime: CourtBookingLeadTime.oneDayPrior,
      );

      expect(highSeasonRule?.callInTimeLabel, '7:40 AM');
      expect(lowSeasonRule?.callInTimeLabel, '7:40 AM');
    });
  });
}
