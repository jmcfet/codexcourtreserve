import 'package:flutter/widgets.dart';

import 'app_user_provider.dart';
import 'booking_provider.dart';
import 'member_provider.dart';

class AppScope extends StatefulWidget {
  const AppScope({
    super.key,
    required this.child,
    required this.userProvider,
    required this.memberProvider,
    required this.bookingProvider,
  });

  final Widget child;
  final AppUserProvider userProvider;
  final MemberProvider memberProvider;
  final BookingProvider bookingProvider;

  static AppUserProvider user(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_UserScope>()!.notifier!;

  static MemberProvider members(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MemberScope>()!.notifier!;

  static BookingProvider bookings(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BookingScope>()!.notifier!;

  @override
  State<AppScope> createState() => _AppScopeState();
}

class _AppScopeState extends State<AppScope> {
  @override
  void dispose() {
    widget.userProvider.dispose();
    widget.memberProvider.dispose();
    widget.bookingProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _UserScope(
      notifier: widget.userProvider,
      child: _MemberScope(
        notifier: widget.memberProvider,
        child: _BookingScope(
          notifier: widget.bookingProvider,
          child: widget.child,
        ),
      ),
    );
  }
}

class _UserScope extends InheritedNotifier<AppUserProvider> {
  const _UserScope({required super.notifier, required super.child});
}

class _MemberScope extends InheritedNotifier<MemberProvider> {
  const _MemberScope({required super.notifier, required super.child});
}

class _BookingScope extends InheritedNotifier<BookingProvider> {
  const _BookingScope({required super.notifier, required super.child});
}
