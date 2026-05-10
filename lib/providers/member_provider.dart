import 'package:flutter/foundation.dart';

import '../models/member.dart';
import 'member_database_provider.dart';

class MemberProvider extends ChangeNotifier {
  MemberProvider(
    this._members, {
    MemberDatabaseProvider? databaseProvider,
  }) : _databaseProvider = databaseProvider;

  factory MemberProvider.mock() {
    return MemberProvider(_mockMembers());
  }

  factory MemberProvider.remoteWithMockFallback({
    required MemberDatabaseProvider databaseProvider,
  }) {
    final provider = MemberProvider(
      _mockMembers(),
      databaseProvider: databaseProvider,
    );
    Future<void>.microtask(provider.refreshMembers);
    return provider;
  }

  static List<Member> _mockMembers() {
    const names = <String>[
      'Alex Morgan',
      'Bailey Chen',
      'Casey Rivera',
      'Devon Brooks',
      'Elliot Smith',
      'Finley Adams',
      'Gray Taylor',
      'Harper Patel',
      'Indigo Davis',
      'Jamie Wilson',
      'Kai Thompson',
      'Logan Hughes',
      'Morgan Price',
      'Noah Bennett',
      'Parker Reed',
      'Quinn Kelly',
      'Riley Scott',
      'Sam Carter',
      'Taylor Murphy',
      'Avery Young',
    ];

    return [
      for (var i = 0; i < names.length; i++)
        Member(
          id: 'member-${i + 1}',
          name: names[i],
          email: _emailFor(names[i]),
          phoneNumber: '555-010-${(i + 1).toString().padLeft(2, '0')}',
        ),
    ];
  }

  final MemberDatabaseProvider? _databaseProvider;
  List<Member> _members;
  bool _isLoading = false;
  String? _errorMessage;

  List<Member> get members => List.unmodifiable(_members);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> refreshMembers() async {
    final databaseProvider = _databaseProvider;
    if (databaseProvider == null || _isLoading) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final remoteMembers = await databaseProvider.getMembers();
      if (remoteMembers.isNotEmpty) {
        _members = remoteMembers;
      }
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _databaseProvider?.close();
    super.dispose();
  }

  static String _emailFor(String name) {
    final handle = name.toLowerCase().replaceAll(' ', '.');
    return '$handle@example.com';
  }
}
