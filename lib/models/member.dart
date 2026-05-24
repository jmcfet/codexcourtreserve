class Member {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    final firstName = _readString(json, const ['firstName', 'firstname']);
    final lastName = _readString(json, const ['lastName', 'lastname']);
    final combinedName = [
      firstName,
      lastName,
    ].whereType<String>().join(' ').trim();
    final name = _readString(json, const [
      'name',
      'fullName',
      'displayName',
      'userName',
      'username',
    ]);

    final email = _readString(json, const ['email', 'emailAddress']);
    final id =
        _readString(json, const ['id', 'userId', 'accountId']) ??
        email ??
        name ??
        combinedName;

    return Member(
      id: id,
      name: name ?? combinedName,
      email: email ?? '',
      phoneNumber:
          _readString(json, const [
            'phoneNumber',
            'phonenumber',
            'phone',
            'mobilePhone',
            'mobile',
          ]) ??
          '',
    );
  }

  final String id;
  final String name;
  final String email;
  final String phoneNumber;

  bool get isGuest {
    const guestNames = {'guest1', 'guest2', 'guest3'};
    final emailHandle = email.split('@').first;
    return guestNames.contains(id.trim().toLowerCase()) ||
        guestNames.contains(name.trim().toLowerCase()) ||
        guestNames.contains(emailHandle.trim().toLowerCase());
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
    };
  }

  static String? _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key] ?? _readCaseInsensitive(json, key);
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  static Object? _readCaseInsensitive(Map<String, dynamic> json, String key) {
    final normalizedKey = key.toLowerCase();
    for (final entry in json.entries) {
      if (entry.key.toLowerCase() == normalizedKey) {
        return entry.value;
      }
    }
    return null;
  }
}
