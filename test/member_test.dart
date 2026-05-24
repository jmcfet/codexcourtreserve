import 'package:flutter_test/flutter_test.dart';
import 'package:mycourt/models/member.dart';

void main() {
  test('guest1 guest2 and guest3 are treated as guests', () {
    expect(
      const Member(
        id: 'member-1',
        name: 'guest1',
        email: 'guest1@example.com',
        phoneNumber: '',
      ).isGuest,
      isTrue,
    );
    expect(
      const Member(
        id: 'GUEST2',
        name: 'Temporary Player',
        email: 'temporary@example.com',
        phoneNumber: '',
      ).isGuest,
      isTrue,
    );
    expect(
      const Member(
        id: 'member-3',
        name: 'Temporary Player',
        email: 'guest3@example.com',
        phoneNumber: '',
      ).isGuest,
      isTrue,
    );
  });

  test('regular members are not treated as guests', () {
    expect(
      const Member(
        id: 'member-4',
        name: 'Alex Morgan',
        email: 'alex.morgan@example.com',
        phoneNumber: '',
      ).isGuest,
      isFalse,
    );
  });
}
