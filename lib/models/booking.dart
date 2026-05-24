import 'app_user.dart';
import 'court_reservation_rule.dart';
import 'member.dart';

enum BookingOwner { member, admin }

enum BookingPurpose { play, maintenance, pro, clinic, lottery }

class Booking {
  const Booking({
    required this.id,
    required this.date,
    required this.courtNumber,
    required this.startMinutes,
    required this.durationMinutes,
    required this.owner,
    required this.purpose,
    required this.createdBy,
    this.members = const <Member>[],
    this.playType,
    this.recurrenceId,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: _readString(json, 'id'),
      date: DateTime.parse(_readString(json, 'date')),
      courtNumber: _readInt(json, 'courtNumber'),
      startMinutes: _readInt(json, 'startMinutes'),
      durationMinutes: _readInt(json, 'durationMinutes'),
      owner: _enumFromName(BookingOwner.values, _readString(json, 'owner')),
      purpose: _enumFromName(
        BookingPurpose.values,
        _readString(json, 'purpose'),
      ),
      createdBy: AppUser.fromJson(
        Map<String, dynamic>.from(json['createdBy'] as Map),
      ),
      members: (json['members'] as List? ?? const <Object>[])
          .whereType<Map>()
          .map((member) => Member.fromJson(Map<String, dynamic>.from(member)))
          .toList(growable: false),
      playType: json['playType'] == null
          ? null
          : _enumFromName(CourtPlayType.values, json['playType'].toString()),
      recurrenceId: json['recurrenceId']?.toString(),
    );
  }

  final String id;
  final DateTime date;
  final int courtNumber;
  final int startMinutes;
  final int durationMinutes;
  final BookingOwner owner;
  final BookingPurpose purpose;
  final AppUser createdBy;
  final List<Member> members;
  final CourtPlayType? playType;
  final String? recurrenceId;

  int get endMinutes => startMinutes + durationMinutes;
  bool get isAdminOwned => owner == BookingOwner.admin;

  bool canBeManagedBy(AppUser user) {
    if (isAdminOwned) {
      return user.isAdmin;
    }

    final userEmail = user.email.trim().toLowerCase();
    if (userEmail.isEmpty) {
      return false;
    }

    return members.any(
      (member) => member.email.trim().toLowerCase() == userEmail,
    );
  }

  bool coversSlot(int slotStartMinutes) {
    return slotStartMinutes >= startMinutes && slotStartMinutes < endMinutes;
  }

  bool overlaps(int candidateStartMinutes, int candidateDurationMinutes) {
    final candidateEnd = candidateStartMinutes + candidateDurationMinutes;
    return candidateStartMinutes < endMinutes && candidateEnd > startMinutes;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'date': _dateOnly(date).toIso8601String(),
      'courtNumber': courtNumber,
      'startMinutes': startMinutes,
      'durationMinutes': durationMinutes,
      'owner': owner.name,
      'purpose': purpose.name,
      'createdBy': createdBy.toJson(),
      'members': members.map((member) => member.toJson()).toList(),
      'playType': playType?.name,
      'recurrenceId': recurrenceId,
    };
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null || value.toString().isEmpty) {
      throw FormatException('Missing required booking field: $key');
    }
    return value.toString();
  }

  static int _readInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    return int.parse(_readString(json, key));
  }

  static T _enumFromName<T extends Enum>(List<T> values, String name) {
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw FormatException('Unknown enum value: $name'),
    );
  }
}
