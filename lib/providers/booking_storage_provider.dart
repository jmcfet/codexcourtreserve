import 'dart:convert';
import 'dart:io';

import '../models/booking.dart';

abstract class BookingStorageProvider {
  Future<List<Booking>> loadBookings();
  Future<void> saveBookings(List<Booking> bookings);
}

class LocalFileBookingStorageProvider implements BookingStorageProvider {
  LocalFileBookingStorageProvider({String? filePath})
    : filePath = filePath ?? 'courtmaster_bookings.json';

  final String filePath;

  @override
  Future<List<Booking>> loadBookings() async {
    final file = File(filePath);
    if (!await file.exists()) {
      return <Booking>[];
    }

    final contents = await file.readAsString();
    if (contents.trim().isEmpty) {
      return <Booking>[];
    }

    final decoded = jsonDecode(contents);
    if (decoded is! List) {
      throw const FormatException(
        'Booking storage file must contain a JSON list',
      );
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Booking.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> saveBookings(List<Booking> bookings) async {
    final file = File(filePath);
    final parent = file.parent;
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }

    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(
      encoder.convert(bookings.map((booking) => booking.toJson()).toList()),
    );
  }
}

class DatabaseBookingStorageProvider implements BookingStorageProvider {
  const DatabaseBookingStorageProvider();

  @override
  Future<List<Booking>> loadBookings() {
    throw UnimplementedError(
      'Database booking storage is not implemented yet. Implement this class '
      'against the future booking API/database and inject it into BookingProvider.',
    );
  }

  @override
  Future<void> saveBookings(List<Booking> bookings) {
    throw UnimplementedError(
      'Database booking storage is not implemented yet. Implement this class '
      'against the future booking API/database and inject it into BookingProvider.',
    );
  }
}
