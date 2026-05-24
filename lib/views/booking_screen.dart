import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/court_reservation_rule.dart';
import '../models/member.dart';
import '../models/recurrence_rule.dart';
import '../providers/app_scope.dart';
import '../providers/app_user_provider.dart';
import '../providers/booking_provider.dart';
import 'widgets/booking_grid.dart';
import 'widgets/day_picker.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = _dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final userProvider = AppScope.user(context);
    final user = userProvider.currentUser;
    final bookings = AppScope.bookings(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CourtMaster'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => _showLoginDialog(context),
              icon: const Icon(Icons.login),
              label: const Text('Login'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<AppRole>(
              segments: const [
                ButtonSegment(
                  value: AppRole.user,
                  icon: Icon(Icons.person_outline),
                  label: Text('User'),
                ),
                ButtonSegment(
                  value: AppRole.admin,
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  label: Text('Admin'),
                ),
              ],
              selected: {user.role},
              onSelectionChanged: (selection) {
                userProvider.setRole(selection.first);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: user.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showAdminHoldDialog(context),
              icon: const Icon(Icons.event_repeat),
              label: const Text('Admin hold'),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: _ToolbarSummary(
                user: user,
                bookingCount: bookings.bookingsForDate(_selectedDate).length,
              ),
            ),
            if (bookings.isLoading || bookings.storageError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _BookingStorageStatus(bookings: bookings),
              ),
            DayPicker(
              selectedDate: _selectedDate,
              onSelected: (date) => setState(() => _selectedDate = date),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: BookingGrid(
                selectedDate: _selectedDate,
                onOpenSlot: (courtNumber, startMinutes) {
                  if (!user.isAuthenticated) {
                    _showResultSnackBar(
                      context,
                      'Log in before booking a court',
                    );
                    return;
                  }
                  _showMemberBookingDialog(
                    context,
                    courtNumber: courtNumber,
                    startMinutes: startMinutes,
                  );
                },
                onBookedSlot: (booking) =>
                    _showBookingDetails(context, booking),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLoginDialog(BuildContext context) async {
    final userProvider = AppScope.user(context);
    final userNameController = TextEditingController();
    final passwordController = TextEditingController();
    var obscurePassword = true;
    var isSubmitting = false;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Login'),
                content: SizedBox(
                  width: 360,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: userNameController,
                        autofocus: true,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'User name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        onSubmitted: isSubmitting
                            ? null
                            : (_) async {
                                setDialogState(() => isSubmitting = true);
                                final dialogClosed = await _submitLogin(
                                  dialogContext,
                                  userProvider,
                                  userNameController,
                                  passwordController,
                                );
                                if (mounted && !dialogClosed) {
                                  setDialogState(() => isSubmitting = false);
                                }
                              },
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: isSubmitting
                                ? null
                                : () {
                                    setDialogState(
                                      () => obscurePassword = !obscurePassword,
                                    );
                                  },
                          ),
                        ),
                      ),
                      if (isSubmitting) ...[
                        const SizedBox(height: 16),
                        const LinearProgressIndicator(),
                      ],
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton.icon(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            setDialogState(() => isSubmitting = true);
                            final dialogClosed = await _submitLogin(
                              dialogContext,
                              userProvider,
                              userNameController,
                              passwordController,
                            );
                            if (mounted && !dialogClosed) {
                              setDialogState(() => isSubmitting = false);
                            }
                          },
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Login'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      userNameController.dispose();
      passwordController.dispose();
    }
  }

  Future<bool> _submitLogin(
    BuildContext dialogContext,
    AppUserProvider userProvider,
    TextEditingController userNameController,
    TextEditingController passwordController,
  ) async {
    final userName = userNameController.text.trim();
    final password = passwordController.text;
    if (userName.isEmpty || password.isEmpty) {
      _showResultSnackBar(context, 'Enter a user name and password');
      return false;
    }

    final loggedIn = await userProvider.login(
      userName: userName,
      password: password,
    );
    passwordController.clear();

    if (!mounted || !dialogContext.mounted) {
      return true;
    }

    if (loggedIn) {
      Navigator.of(dialogContext).pop();
      _showResultSnackBar(
        context,
        'Logged in as ${userProvider.currentUser.name}',
      );
      return true;
    } else {
      _showResultSnackBar(context, userProvider.loginError ?? 'Login failed');
      return false;
    }
  }

  Future<void> _showMemberBookingDialog(
    BuildContext context, {
    required int courtNumber,
    required int startMinutes,
  }) async {
    final bookingProvider = AppScope.bookings(context);
    final members = AppScope.members(context).members;
    final user = AppScope.user(context).currentUser;
    if (!user.isAuthenticated) {
      _showResultSnackBar(context, 'Log in before booking a court');
      return;
    }
    var duration = 60;
    var bookingType = 'Doubles';
    final selectedMembers = List<Member?>.filled(4, null)
      ..[0] = _memberForCurrentUser(user);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final playType = bookingType == 'Singles'
                ? CourtPlayType.singles
                : CourtPlayType.doubles;
            final playerCount = playType == CourtPlayType.singles ? 2 : 4;
            final promptedMembers = selectedMembers
                .take(playerCount)
                .toList(growable: false);
            final timeSlot = CourtReservationRules.tryTimeSlotForStartMinutes(
              startMinutes,
            );
            final today = DateTime.now();
            final daysAhead = CourtReservationRules.daysUntilPlay(
              bookingDate: today,
              playDate: _selectedDate,
            );
            final reservationRule = timeSlot == null
                ? null
                : CourtReservationRules.findRuleForBookingDate(
                    bookingDate: today,
                    playDate: _selectedDate,
                    playType: playType,
                    timeSlot: timeSlot,
                  );
            final ruleAllowsBooking =
                reservationRule != null &&
                CourtReservationRules.isCallInOpen(
                  rule: reservationRule,
                  bookingDateTime: DateTime.now(),
                );
            final guestCount = promptedMembers
                .whereType<Member>()
                .where((member) => member.isGuest)
                .length;
            final guestsAllowed =
                reservationRule?.maxGuests == null ||
                guestCount <= reservationRule!.maxGuests!;
            final canSubmit =
                ruleAllowsBooking &&
                guestsAllowed &&
                promptedMembers.every((member) => member != null) &&
                bookingProvider.canBook(
                  date: _selectedDate,
                  courtNumber: courtNumber,
                  startMinutes: startMinutes,
                  durationMinutes: duration,
                );

            return AlertDialog(
              title: Text('Book Court $courtNumber'),
              content: SizedBox(
                width: 500,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_formatDate(_selectedDate)} at ${_formatTime(startMinutes)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 60, label: Text('60 min')),
                        ButtonSegment(value: 90, label: Text('90 min')),
                      ],
                      selected: {duration},
                      onSelectionChanged: (value) {
                        setDialogState(() => duration = value.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'Singles',
                          icon: Icon(Icons.person_outline),
                          label: Text('Singles'),
                        ),
                        ButtonSegment(
                          value: 'Doubles',
                          icon: Icon(Icons.groups_outlined),
                          label: Text('Doubles'),
                        ),
                      ],
                      selected: {bookingType},
                      onSelectionChanged: (value) {
                        setDialogState(() {
                          bookingType = value.first;
                          if (bookingType == 'Singles') {
                            selectedMembers[2] = null;
                            selectedMembers[3] = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _ReservationRuleNotice(
                      rule: reservationRule,
                      timeSlot: timeSlot,
                      daysAhead: daysAhead,
                      isOpen: ruleAllowsBooking,
                      guestCount: guestCount,
                      guestsAllowed: guestsAllowed,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'PLAYERS',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffdce8dc),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$playerCount players',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: const Color(0xff245a3d),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0; index < playerCount; index++) ...[
                      _PlayerSelectorRow(
                        index: index,
                        selectedMember: selectedMembers[index],
                        members: members,
                        selectedMembers: promptedMembers,
                        enabled: index != 0,
                        onSelected: (member) => setDialogState(
                          () => selectedMembers[index] = member,
                        ),
                      ),
                      if (index != playerCount - 1) const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: canSubmit
                      ? () {
                          final booked = bookingProvider.addMemberBooking(
                            date: _selectedDate,
                            courtNumber: courtNumber,
                            startMinutes: startMinutes,
                            durationMinutes: duration,
                            members: promptedMembers.whereType<Member>().toList(
                              growable: false,
                            ),
                            playType: playType,
                            createdBy: user,
                          );
                          Navigator.of(dialogContext).pop();
                          _showResultSnackBar(
                            context,
                            booked ? 'Booking added' : 'Slot is no longer free',
                          );
                        }
                      : null,
                  icon: const Icon(Icons.check),
                  label: const Text('Reserve'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAdminHoldDialog(BuildContext context) async {
    final bookingProvider = AppScope.bookings(context);
    final user = AppScope.user(context).currentUser;
    final selectedCourts = <int>{2, 3};
    final weekdays = <int>{
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    };
    var startMinutes = 12 * 60;
    var duration = 60;
    var months = 3;
    var purpose = BookingPurpose.maintenance;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Recurring admin hold'),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Courts',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final court in bookingProvider.courts)
                            FilterChip(
                              label: Text('${court.number}'),
                              selected: selectedCourts.contains(court.number),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    selectedCourts.add(court.number);
                                  } else {
                                    selectedCourts.remove(court.number);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<BookingPurpose>(
                        initialValue: purpose,
                        decoration: const InputDecoration(labelText: 'Purpose'),
                        items: const [
                          DropdownMenuItem(
                            value: BookingPurpose.maintenance,
                            child: Text('Maintenance'),
                          ),
                          DropdownMenuItem(
                            value: BookingPurpose.pro,
                            child: Text('Pro'),
                          ),
                          DropdownMenuItem(
                            value: BookingPurpose.clinic,
                            child: Text('Clinic'),
                          ),
                          DropdownMenuItem(
                            value: BookingPurpose.lottery,
                            child: Text('Lottery'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => purpose = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: startMinutes,
                        decoration: const InputDecoration(
                          labelText: 'Start time',
                        ),
                        items: [
                          for (final minutes in bookingProvider.slotStarts)
                            DropdownMenuItem(
                              value: minutes,
                              child: Text(_formatTime(minutes)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => startMinutes = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 60, label: Text('60 min')),
                          ButtonSegment(value: 90, label: Text('90 min')),
                        ],
                        selected: {duration},
                        onSelectionChanged: (value) {
                          setDialogState(() => duration = value.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Days',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (
                            var day = DateTime.monday;
                            day <= DateTime.sunday;
                            day++
                          )
                            FilterChip(
                              label: Text(_weekdayShort(day)),
                              selected: weekdays.contains(day),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    weekdays.add(day);
                                  } else {
                                    weekdays.remove(day);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: months,
                        decoration: const InputDecoration(
                          labelText: 'Repeat for',
                        ),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('1 month')),
                          DropdownMenuItem(value: 2, child: Text('2 months')),
                          DropdownMenuItem(value: 3, child: Text('3 months')),
                          DropdownMenuItem(value: 6, child: Text('6 months')),
                          DropdownMenuItem(value: 12, child: Text('12 months')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => months = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: selectedCourts.isEmpty || weekdays.isEmpty
                      ? null
                      : () {
                          final added = bookingProvider.addRecurringAdminHold(
                            courts: selectedCourts.toList(growable: false),
                            startMinutes: startMinutes,
                            durationMinutes: duration,
                            purpose: purpose,
                            rule: RecurrenceRule(
                              startDate: _selectedDate,
                              months: months,
                              weekdays: weekdays,
                            ),
                            createdBy: user,
                          );
                          Navigator.of(dialogContext).pop();
                          _showResultSnackBar(
                            context,
                            'Added $added admin holds',
                          );
                        },
                  icon: const Icon(Icons.lock_clock),
                  label: const Text('Create holds'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showBookingDetails(
    BuildContext context,
    Booking booking,
  ) async {
    final user = AppScope.user(context).currentUser;
    final canCancel = booking.canBeManagedBy(user);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(_purposeLabel(booking.purpose)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Court ${booking.courtNumber}'),
              Text(
                '${_formatDate(booking.date)} at ${_formatTime(booking.startMinutes)}',
              ),
              Text('${booking.durationMinutes} minutes'),
              if (booking.playType != null)
                Text(_playTypeLabel(booking.playType!)),
              if (booking.members.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(booking.members.map((member) => member.name).join(', ')),
              ],
              if (booking.isAdminOwned) ...[
                const SizedBox(height: 12),
                const Text('Admin booking. Only admins can change this court.'),
              ],
              if (!booking.isAdminOwned && !canCancel) ...[
                const SizedBox(height: 12),
                const Text(
                  'Only players in this booking group can change or remove it.',
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            if (canCancel)
              FilledButton.tonalIcon(
                onPressed: () {
                  final removed = AppScope.bookings(
                    context,
                  ).cancelBooking(booking, user);
                  Navigator.of(dialogContext).pop();
                  _showResultSnackBar(
                    context,
                    removed ? 'Booking removed' : 'Booking was not changed',
                  );
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
          ],
        );
      },
    );
  }

  void _showResultSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Member _memberForCurrentUser(AppUser user) {
    return Member(
      id: 'current-user-${user.email}',
      name: user.name,
      email: user.email,
      phoneNumber: '',
    );
  }
}

class _BookingStorageStatus extends StatelessWidget {
  const _BookingStorageStatus({required this.bookings});

  final BookingProvider bookings;

  @override
  Widget build(BuildContext context) {
    final error = bookings.storageError;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: error == null
            ? colorScheme.surfaceContainerHighest
            : colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            error == null ? Icons.sync : Icons.error_outline,
            size: 18,
            color: error == null
                ? colorScheme.onSurfaceVariant
                : colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error == null
                  ? 'Loading saved bookings...'
                  : 'Booking storage error: $error',
              style: theme.textTheme.bodySmall?.copyWith(
                color: error == null
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReservationRuleNotice extends StatelessWidget {
  const _ReservationRuleNotice({
    required this.rule,
    required this.timeSlot,
    required this.daysAhead,
    required this.isOpen,
    required this.guestCount,
    required this.guestsAllowed,
  });

  final CourtReservationRule? rule;
  final CourtTimeSlot? timeSlot;
  final int daysAhead;
  final bool isOpen;
  final int guestCount;
  final bool guestsAllowed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final message = _message;
    final statusOk = isOpen && guestsAllowed;
    final icon = statusOk ? Icons.check_circle_outline : Icons.info_outline;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusOk
            ? const Color(0xffdce8dc)
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: statusOk
              ? const Color(0xff8daf92)
              : colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: statusOk
                ? const Color(0xff245a3d)
                : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: statusOk
                    ? const Color(0xff245a3d)
                    : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _message {
    if (timeSlot == null) {
      return 'This start time is not available under the reservation call-in chart.';
    }
    if (daysAhead < 0) {
      return 'Past dates cannot be booked.';
    }
    final activeRule = rule;
    if (activeRule == null) {
      return 'No reservation rule allows this play type for the selected date and time this far in advance.';
    }
    final guestText = guestCount == 1
        ? '1 guest selected'
        : '$guestCount guests selected';
    if (!isOpen) {
      return 'Call in ${activeRule.leadTimeLabel.toLowerCase()} at ${activeRule.callInTimeLabel}. ${activeRule.guestLabel}. $guestText.';
    }
    if (!guestsAllowed) {
      return '${activeRule.guestLabel}. $guestText, so this booking cannot be reserved.';
    }
    return '${activeRule.leadTimeLabel}: call-in opened at ${activeRule.callInTimeLabel}. ${activeRule.guestLabel}. $guestText.';
  }
}

class _ToolbarSummary extends StatelessWidget {
  const _ToolbarSummary({required this.user, required this.bookingCount});

  final AppUser user;
  final int bookingCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tennis court booking',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text('${user.name} - ${user.email}'),
            ],
          ),
        ),
        Badge(
          label: Text('$bookingCount'),
          child: const Icon(Icons.calendar_month_outlined, size: 30),
        ),
      ],
    );
  }
}

class _PlayerSelectorRow extends StatelessWidget {
  const _PlayerSelectorRow({
    required this.index,
    required this.selectedMember,
    required this.members,
    required this.selectedMembers,
    required this.onSelected,
    this.enabled = true,
  });

  final int index;
  final Member? selectedMember;
  final List<Member> members;
  final List<Member?> selectedMembers;
  final ValueChanged<Member?> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final selectedInOtherRows = <Member>{
      for (final member in selectedMembers)
        if (member != null && member != selectedMember) member,
    };

    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: index == 0
                ? const Color(0xff245a3d)
                : const Color(0xffe6e3dd),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${index + 1}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: index == 0 ? Colors.white : const Color(0xff9a968e),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Autocomplete<Member>(
            initialValue: TextEditingValue(text: selectedMember?.name ?? ''),
            displayStringForOption: (member) => member.name,
            optionsBuilder: (textEditingValue) {
              if (!enabled) {
                return const Iterable<Member>.empty();
              }
              final query = textEditingValue.text.trim().toLowerCase();
              return members
                  .where((member) => !selectedInOtherRows.contains(member))
                  .where(
                    (member) =>
                        query.isEmpty ||
                        member.name.toLowerCase().contains(query),
                  )
                  .take(30);
            },
            onSelected: (member) {
              if (enabled) {
                onSelected(member);
              }
            },
            fieldViewBuilder:
                (context, textController, focusNode, onFieldSubmitted) {
                  return TextField(
                    controller: textController,
                    focusNode: focusNode,
                    readOnly: !enabled,
                    onChanged: (value) {
                      if (!enabled) {
                        return;
                      }
                      if (selectedMember != null &&
                          value != selectedMember!.name) {
                        onSelected(null);
                      }
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: enabled
                          ? Colors.white
                          : const Color(0xfff3f1ec),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 17,
                      ),
                      hintText: index == 0
                          ? 'Select player 1 (required)'
                          : 'Select player ${index + 1}',
                      suffixIcon: selectedMember == null
                          ? const Icon(Icons.keyboard_arrow_down)
                          : enabled
                          ? IconButton(
                              tooltip: 'Clear player ${index + 1}',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                textController.clear();
                                onSelected(null);
                              },
                            )
                          : const Icon(Icons.lock_outline),
                    ),
                  );
                },
            optionsViewBuilder: (context, onSelectedOption, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 398,
                      maxHeight: 260,
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, optionIndex) {
                        final member = options.elementAt(optionIndex);
                        final memberDetails = [
                          if (member.email.isNotEmpty) member.email,
                          if (member.phoneNumber.isNotEmpty) member.phoneNumber,
                        ].join(' - ');
                        return ListTile(
                          dense: true,
                          title: Text(member.name),
                          subtitle: memberDetails.isEmpty
                              ? null
                              : Text(memberDetails),
                          onTap: () => onSelectedOption(member),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

String _playTypeLabel(CourtPlayType playType) {
  return switch (playType) {
    CourtPlayType.singles => 'Singles',
    CourtPlayType.doubles => 'Doubles',
    CourtPlayType.ballMachine => 'Ball machine',
  };
}

String _purposeLabel(BookingPurpose purpose) {
  return switch (purpose) {
    BookingPurpose.play => 'Member booking',
    BookingPurpose.maintenance => 'Maintenance',
    BookingPurpose.pro => 'Pro court',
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

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _weekdayShort(int weekday) {
  return const {
    DateTime.monday: 'Mon',
    DateTime.tuesday: 'Tue',
    DateTime.wednesday: 'Wed',
    DateTime.thursday: 'Thu',
    DateTime.friday: 'Fri',
    DateTime.saturday: 'Sat',
    DateTime.sunday: 'Sun',
  }[weekday]!;
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
