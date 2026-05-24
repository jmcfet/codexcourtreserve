import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/court.dart';
import '../models/court_reservation_rule.dart';
import '../models/member.dart';
import '../models/recurrence_rule.dart';
import 'booking_storage_provider.dart';

class BookingProvider extends ChangeNotifier {
  BookingProvider({
    List<Booking>? bookings,
    BookingStorageProvider? storageProvider,
  }) : _bookings = bookings ?? <Booking>[],
       _storageProvider = storageProvider {
    if (_storageProvider != null) {
      Future<void>.microtask(loadBookings);
    }
  }

  factory BookingProvider.seeded() {
    return BookingProvider();
  }

  factory BookingProvider.localFile({String? filePath}) {
    return BookingProvider(
      storageProvider: LocalFileBookingStorageProvider(filePath: filePath),
    );
  }

  factory BookingProvider.database({
    required BookingStorageProvider storageProvider,
  }) {
    return BookingProvider(storageProvider: storageProvider);
  }

  static const int firstSlotMinutes = 7 * 60;
  static const int lastSlotStartMinutes = 22 * 60;
  static const int slotMinutes = 30;

  final List<Court> courts = const <Court>[
    Court(number: 1, name: 'Court 1'),
    Court(number: 2, name: 'Court 2'),
    Court(number: 3, name: 'Court 3'),
    Court(number: 4, name: 'Court 4'),
    Court(number: 5, name: 'Court 5'),
    Court(number: 6, name: 'Court 6'),
    Court(number: 7, name: 'Court 7'),
    Court(number: 8, name: 'Court 8'),
  ];

  final List<Booking> _bookings;
  final BookingStorageProvider? _storageProvider;
  bool _isLoading = false;
  String? _storageError;

  bool get isLoading => _isLoading;
  String? get storageError => _storageError;

  List<int> get slotStarts => List<int>.generate(
    ((lastSlotStartMinutes - firstSlotMinutes) ~/ slotMinutes) + 1,
    (index) => firstSlotMinutes + (index * slotMinutes),
  );

  Future<void> loadBookings() async {
    final storageProvider = _storageProvider;
    if (storageProvider == null || _isLoading) {
      return;
    }

    _isLoading = true;
    _storageError = null;
    notifyListeners();

    try {
      final loadedBookings = await storageProvider.loadBookings();
      _bookings
        ..clear()
        ..addAll(loadedBookings);
    } catch (error) {
      _storageError = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Booking> bookingsForDate(DateTime date) {
    return _bookings
        .where((booking) => _isSameDate(booking.date, date))
        .toList(growable: false);
  }

  Booking? bookingAt({
    required DateTime date,
    required int courtNumber,
    required int slotStartMinutes,
  }) {
    for (final booking in _bookings) {
      if (_isSameDate(booking.date, date) &&
          booking.courtNumber == courtNumber &&
          booking.coversSlot(slotStartMinutes)) {
        return booking;
      }
    }
    return null;
  }

  bool canBook({
    required DateTime date,
    required int courtNumber,
    required int startMinutes,
    required int durationMinutes,
  }) {
    if (startMinutes < firstSlotMinutes ||
        startMinutes + durationMinutes > lastSlotStartMinutes + slotMinutes) {
      return false;
    }

    return !_bookings.any(
      (booking) =>
          _isSameDate(booking.date, date) &&
          booking.courtNumber == courtNumber &&
          booking.overlaps(startMinutes, durationMinutes),
    );
  }

  bool addMemberBooking({
    required DateTime date,
    required int courtNumber,
    required int startMinutes,
    required int durationMinutes,
    required List<Member> members,
    required CourtPlayType playType,
    required AppUser createdBy,
  }) {
    if (!canBook(
      date: date,
      courtNumber: courtNumber,
      startMinutes: startMinutes,
      durationMinutes: durationMinutes,
    )) {
      return false;
    }

    _bookings.add(
      Booking(
        id: _newId('play'),
        date: _dateOnly(date),
        courtNumber: courtNumber,
        startMinutes: startMinutes,
        durationMinutes: durationMinutes,
        owner: BookingOwner.member,
        purpose: BookingPurpose.play,
        members: members
            .take(playType == CourtPlayType.singles ? 2 : 4)
            .toList(growable: false),
        playType: playType,
        createdBy: createdBy,
      ),
    );
    notifyListeners();
    _saveBookings();
    return true;
  }

  int addRecurringAdminHold({
    required List<int> courts,
    required int startMinutes,
    required int durationMinutes,
    required BookingPurpose purpose,
    required RecurrenceRule rule,
    required AppUser createdBy,
  }) {
    final recurrenceId = _newId('repeat');
    var added = 0;
    for (
      var day = _dateOnly(rule.startDate);
      !day.isAfter(rule.endDate);
      day = day.add(const Duration(days: 1))
    ) {
      if (!rule.appliesTo(day)) {
        continue;
      }
      for (final court in courts) {
        if (canBook(
          date: day,
          courtNumber: court,
          startMinutes: startMinutes,
          durationMinutes: durationMinutes,
        )) {
          _bookings.add(
            Booking(
              id: _newId('admin'),
              date: day,
              courtNumber: court,
              startMinutes: startMinutes,
              durationMinutes: durationMinutes,
              owner: BookingOwner.admin,
              purpose: purpose,
              createdBy: createdBy,
              recurrenceId: recurrenceId,
            ),
          );
          added++;
        }
      }
    }

    if (added > 0) {
      notifyListeners();
      _saveBookings();
    }
    return added;
  }

  bool cancelBooking(Booking booking, AppUser user) {
    if (!booking.canBeManagedBy(user)) {
      return false;
    }
    final bookingIndex = _bookings.indexWhere((item) => item.id == booking.id);
    final removed = bookingIndex != -1;
    if (removed) {
      _bookings.removeAt(bookingIndex);
    }
    if (removed) {
      notifyListeners();
      _saveBookings();
    }
    return removed;
  }

  Future<void> _saveBookings() async {
    final storageProvider = _storageProvider;
    if (storageProvider == null) {
      return;
    }

    try {
      await storageProvider.saveBookings(List<Booking>.unmodifiable(_bookings));
      _storageError = null;
    } catch (error) {
      _storageError = error.toString();
      notifyListeners();
    }
  }

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_bookings.length}';

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
