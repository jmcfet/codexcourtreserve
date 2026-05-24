import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/court_reservation_rule.dart';
import '../../providers/app_scope.dart';

class BookingGrid extends StatefulWidget {
  const BookingGrid({
    super.key,
    required this.selectedDate,
    required this.onOpenSlot,
    required this.onBookedSlot,
  });

  final DateTime selectedDate;
  final void Function(int courtNumber, int startMinutes) onOpenSlot;
  final ValueChanged<Booking> onBookedSlot;

  @override
  State<BookingGrid> createState() => _BookingGridState();
}

class _BookingGridState extends State<BookingGrid> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = AppScope.bookings(context);
    const timeColumnWidth = 76.0;
    const courtColumnWidth = 132.0;
    const courtColumnGap = 6.0;
    const rowHeight = 54.0;
    const headerHeight = 44.0;
    final gridWidth =
        timeColumnWidth +
        ((courtColumnWidth + courtColumnGap) * bookings.courts.length);

    return Scrollbar(
      controller: _horizontalController,
      thumbVisibility: true,
      trackVisibility: true,
      interactive: true,
      child: SingleChildScrollView(
        controller: _horizontalController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: SizedBox(
          width: gridWidth,
          child: Column(
            children: [
              SizedBox(
                height: headerHeight,
                child: Row(
                  children: [
                    const SizedBox(width: timeColumnWidth),
                    for (final court in bookings.courts)
                      _HeaderCell(width: courtColumnWidth, label: court.name),
                  ],
                ),
              ),
              Expanded(
                child: Scrollbar(
                  controller: _verticalController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _verticalController,
                    child: Column(
                      children: [
                        for (final slot in bookings.slotStarts)
                          SizedBox(
                            height: rowHeight,
                            child: Row(
                              children: [
                                _TimeCell(width: timeColumnWidth, slot: slot),
                                for (final court in bookings.courts)
                                  Builder(
                                    builder: (context) {
                                      final booking = bookings.bookingAt(
                                        date: widget.selectedDate,
                                        courtNumber: court.number,
                                        slotStartMinutes: slot,
                                      );
                                      return _BookingCell(
                                        width: courtColumnWidth,
                                        booking: booking,
                                        isStart: booking?.startMinutes == slot,
                                        onTap: () {
                                          if (booking == null) {
                                            widget.onOpenSlot(
                                              court.number,
                                              slot,
                                            );
                                          } else {
                                            widget.onBookedSlot(booking);
                                          }
                                        },
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.width, required this.label});

  final double width;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      alignment: Alignment.center,
      margin: const EdgeInsets.only(left: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TimeCell extends StatelessWidget {
  const _TimeCell({required this.width, required this.slot});

  final double width;
  final int slot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Text(
            _formatTime(slot),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ),
    );
  }
}

class _BookingCell extends StatelessWidget {
  const _BookingCell({
    required this.width,
    required this.booking,
    required this.isStart,
    required this.onTap,
  });

  final double width;
  final Booking? booking;
  final bool isStart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = booking;
    final color = item == null
        ? Colors.white
        : switch (item.purpose) {
            BookingPurpose.play => const Color(0xff2f7d9a),
            BookingPurpose.maintenance => const Color(0xff8a6a22),
            BookingPurpose.pro => const Color(0xff6c5b9c),
            BookingPurpose.clinic => const Color(0xffb45f3a),
            BookingPurpose.lottery => const Color(0xff3f6f8f),
          };
    final foreground = item == null ? Colors.black87 : Colors.white;

    return Semantics(
      button: true,
      label: item == null ? 'Open slot' : _cellLabel(item),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: width,
          margin: const EdgeInsets.only(left: 6, bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: item == null
                  ? const Color(0xffd8d5cc)
                  : color.withValues(alpha: 0.85),
            ),
          ),
          child: item == null
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Open',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                )
              : isStart
              ? _BookedLabel(booking: item, color: foreground)
              : Icon(
                  Icons.more_horiz,
                  color: foreground.withValues(alpha: 0.75),
                  size: 18,
                ),
        ),
      ),
    );
  }

  String _cellLabel(Booking booking) {
    return '${_purpose(booking.purpose)} court ${booking.courtNumber}';
  }
}

class _BookedLabel extends StatelessWidget {
  const _BookedLabel({required this.booking, required this.color});

  final Booking booking;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final title =
        booking.purpose == BookingPurpose.play && booking.playType != null
        ? _playType(booking.playType!)
        : _purpose(booking.purpose);
    final detail = booking.members.isEmpty
        ? '${booking.durationMinutes} min'
        : booking.members
              .map((member) => member.name.split(' ').first)
              .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(
              booking.isAdminOwned ? Icons.lock_outline : Icons.sports_tennis,
              color: color,
              size: 15,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

String _playType(CourtPlayType playType) {
  return switch (playType) {
    CourtPlayType.singles => 'Singles',
    CourtPlayType.doubles => 'Doubles',
    CourtPlayType.ballMachine => 'Ball Machine',
  };
}

String _purpose(BookingPurpose purpose) {
  return switch (purpose) {
    BookingPurpose.play => 'Booked',
    BookingPurpose.maintenance => 'Watering',
    BookingPurpose.pro => 'Pro',
    BookingPurpose.clinic => 'Clinic',
    BookingPurpose.lottery => 'Lottery',
  };
}

String _formatTime(int minutes) {
  final hour = minutes ~/ 60;
  final minute = minutes % 60;
  final period = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  return '$hour12:${minute.toString().padLeft(2, '0')} $period';
}
