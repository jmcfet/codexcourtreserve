import 'package:flutter_test/flutter_test.dart';
import 'package:mycourt/main.dart';
import 'package:mycourt/providers/app_scope.dart';
import 'package:mycourt/providers/app_user_provider.dart';
import 'package:mycourt/providers/booking_provider.dart';
import 'package:mycourt/providers/member_provider.dart';

void main() {
  testWidgets('shows the booking screen', (tester) async {
    await tester.pumpWidget(
      AppScope(
        userProvider: AppUserProvider(),
        memberProvider: MemberProvider.mock(),
        bookingProvider: BookingProvider.seeded(),
        child: const MyCourtApp(),
      ),
    );

    expect(find.text('CourtMaster'), findsOneWidget);
    expect(find.text('Tennis court booking'), findsOneWidget);
  });
}
