import 'package:flutter/material.dart';

import 'providers/app_scope.dart';
import 'providers/app_user_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/member_database_provider.dart';
import 'providers/member_provider.dart';
import 'views/booking_screen.dart';

void main() {
  runApp(
    AppScope(
      userProvider: AppUserProvider(),
      memberProvider: MemberProvider.remoteWithMockFallback(
        databaseProvider: LandingTennisMemberDatabaseProvider(),
      ),
      bookingProvider: BookingProvider.localFile(),
      child: const MyCourtApp(),
    ),
  );
}

class MyCourtApp extends StatelessWidget {
  const MyCourtApp({super.key});

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xfff6f4ef);
    const ink = Color(0xff20251f);
    const courtGreen = Color(0xff316b4f);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CourtMaster',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: courtGreen,
          brightness: Brightness.light,
          surface: surface,
          onSurface: ink,
        ),
        scaffoldBackgroundColor: surface,
        appBarTheme: const AppBarTheme(
          backgroundColor: surface,
          foregroundColor: ink,
          centerTitle: false,
          elevation: 0,
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          isDense: true,
        ),
      ),
      home: const BookingScreen(),
    );
  }
}
