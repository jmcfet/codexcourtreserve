import 'app_user.dart';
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
    this.recurrenceId,
  });

  final String id;
  final DateTime date;
  final int courtNumber;
  final int startMinutes;
  final int durationMinutes;
  final BookingOwner owner;
  final BookingPurpose purpose;
  final AppUser createdBy;
  final List<Member> members;
  final String? recurrenceId;

  int get endMinutes => startMinutes + durationMinutes;
  bool get isAdminOwned => owner == BookingOwner.admin;

  bool coversSlot(int slotStartMinutes) {
    return slotStartMinutes >= startMinutes && slotStartMinutes < endMinutes;
  }

  bool overlaps(int candidateStartMinutes, int candidateDurationMinutes) {
    final candidateEnd = candidateStartMinutes + candidateDurationMinutes;
    return candidateStartMinutes < endMinutes && candidateEnd > startMinutes;
  }
}
