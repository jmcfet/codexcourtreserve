import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mycourt/models/app_user.dart';
import 'package:mycourt/models/booking.dart';
import 'package:mycourt/models/court_reservation_rule.dart';
import 'package:mycourt/models/member.dart';
import 'package:mycourt/providers/booking_storage_provider.dart';

void main() {
  test('local file booking storage round-trips bookings', () async {
    final tempDir = await Directory.systemTemp.createTemp('mycourt-bookings-');
    addTearDown(() => tempDir.delete(recursive: true));

    final storage = LocalFileBookingStorageProvider(
      filePath: '${tempDir.path}${Platform.pathSeparator}bookings.json',
    );
    final booking = Booking(
      id: 'booking-1',
      date: DateTime(2026, 5, 15),
      courtNumber: 2,
      startMinutes: 8 * 60,
      durationMinutes: 60,
      owner: BookingOwner.member,
      purpose: BookingPurpose.play,
      playType: CourtPlayType.singles,
      createdBy: const AppUser(
        name: 'Test User',
        email: 'test@example.com',
        role: AppRole.user,
        accessToken: 'token',
      ),
      members: const [
        Member(
          id: 'member-1',
          name: 'Test User',
          email: 'test@example.com',
          phoneNumber: '555-0100',
        ),
        Member(
          id: 'member-2',
          name: 'Second Player',
          email: 'second@example.com',
          phoneNumber: '555-0101',
        ),
      ],
    );

    await storage.saveBookings([booking]);
    final loadedBookings = await storage.loadBookings();

    expect(loadedBookings, hasLength(1));
    expect(loadedBookings.single.id, booking.id);
    expect(loadedBookings.single.date, DateTime(2026, 5, 15));
    expect(loadedBookings.single.playType, CourtPlayType.singles);
    expect(loadedBookings.single.members.map((member) => member.name), [
      'Test User',
      'Second Player',
    ]);
  });
}
