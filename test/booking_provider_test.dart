import 'package:flutter_test/flutter_test.dart';
import 'package:mycourt/models/app_user.dart';
import 'package:mycourt/models/court_reservation_rule.dart';
import 'package:mycourt/models/member.dart';
import 'package:mycourt/providers/booking_provider.dart';

void main() {
  const alexUser = AppUser(
    name: 'Alex Morgan',
    email: 'alex.morgan@example.com',
    role: AppRole.user,
    accessToken: 'token',
  );
  const baileyUser = AppUser(
    name: 'Bailey Chen',
    email: 'bailey.chen@example.com',
    role: AppRole.user,
    accessToken: 'token',
  );
  const nonMemberUser = AppUser(
    name: 'Casey Rivera',
    email: 'casey.rivera@example.com',
    role: AppRole.user,
    accessToken: 'token',
  );
  const adminUser = AppUser(
    name: 'Admin User',
    email: 'admin@example.com',
    role: AppRole.admin,
    accessToken: 'token',
  );
  const singlesPlayers = [
    Member(
      id: 'member-1',
      name: 'Alex Morgan',
      email: 'alex.morgan@example.com',
      phoneNumber: '555-0101',
    ),
    Member(
      id: 'member-2',
      name: 'Bailey Chen',
      email: 'bailey.chen@example.com',
      phoneNumber: '555-0102',
    ),
    Member(
      id: 'member-3',
      name: 'Extra Player',
      email: 'extra@example.com',
      phoneNumber: '555-0103',
    ),
  ];

  test('books a singles court with two players', () {
    final provider = BookingProvider.seeded();
    final playDate = DateTime(2026, 5, 16);

    final booked = provider.addMemberBooking(
      date: playDate,
      courtNumber: 1,
      startMinutes: 8 * 60,
      durationMinutes: 60,
      members: singlesPlayers,
      playType: CourtPlayType.singles,
      createdBy: alexUser,
    );

    expect(booked, isTrue);

    final booking = provider.bookingAt(
      date: playDate,
      courtNumber: 1,
      slotStartMinutes: 8 * 60,
    );

    expect(booking, isNotNull);
    expect(booking!.playType, CourtPlayType.singles);
    expect(booking.members, hasLength(2));
    expect(booking.members.map((member) => member.name), [
      'Alex Morgan',
      'Bailey Chen',
    ]);
  });

  test('allows a booking group member to cancel a member booking', () {
    final provider = BookingProvider.seeded();
    final playDate = DateTime(2026, 5, 16);
    provider.addMemberBooking(
      date: playDate,
      courtNumber: 1,
      startMinutes: 8 * 60,
      durationMinutes: 60,
      members: singlesPlayers,
      playType: CourtPlayType.singles,
      createdBy: alexUser,
    );
    final booking = provider.bookingAt(
      date: playDate,
      courtNumber: 1,
      slotStartMinutes: 8 * 60,
    )!;

    final removed = provider.cancelBooking(booking, baileyUser);

    expect(removed, isTrue);
    expect(
      provider.bookingAt(
        date: playDate,
        courtNumber: 1,
        slotStartMinutes: 8 * 60,
      ),
      isNull,
    );
  });

  test('prevents non-members from canceling a member booking', () {
    final provider = BookingProvider.seeded();
    final playDate = DateTime(2026, 5, 16);
    provider.addMemberBooking(
      date: playDate,
      courtNumber: 1,
      startMinutes: 8 * 60,
      durationMinutes: 60,
      members: singlesPlayers,
      playType: CourtPlayType.singles,
      createdBy: alexUser,
    );
    final booking = provider.bookingAt(
      date: playDate,
      courtNumber: 1,
      slotStartMinutes: 8 * 60,
    )!;

    final removed = provider.cancelBooking(booking, nonMemberUser);

    expect(removed, isFalse);
    expect(
      provider.bookingAt(
        date: playDate,
        courtNumber: 1,
        slotStartMinutes: 8 * 60,
      ),
      isNotNull,
    );
  });

  test(
    'prevents admins from canceling member bookings outside their group',
    () {
      final provider = BookingProvider.seeded();
      final playDate = DateTime(2026, 5, 16);
      provider.addMemberBooking(
        date: playDate,
        courtNumber: 1,
        startMinutes: 8 * 60,
        durationMinutes: 60,
        members: singlesPlayers,
        playType: CourtPlayType.singles,
        createdBy: alexUser,
      );
      final booking = provider.bookingAt(
        date: playDate,
        courtNumber: 1,
        slotStartMinutes: 8 * 60,
      )!;

      final removed = provider.cancelBooking(booking, adminUser);

      expect(removed, isFalse);
      expect(
        provider.bookingAt(
          date: playDate,
          courtNumber: 1,
          slotStartMinutes: 8 * 60,
        ),
        isNotNull,
      );
    },
  );
}
