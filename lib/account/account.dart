class Account {
  const Account({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;

  Map<String, String> toJson() {
    return <String, String>{
      'id': id,
      'name': name,
      'email': email,
    };
  }

  static Account? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final id = value['id'];
    final name = value['name'];
    final email = value['email'];
    if (id is! String || name is! String || email is! String) {
      return null;
    }
    if (id.isEmpty || name.isEmpty || email.isEmpty) {
      return null;
    }
    return Account(id: id, name: name, email: email);
  }
}

abstract final class DefaultAccounts {
  static const primary = Account(
    id: 'in4tech',
    name: 'in4tech',
    email: 'in4tech@lang.local',
  );

  static const viral = Account(
    id: 'viral',
    name: 'viral',
    email: 'viral@lang.local',
  );

  static const all = <Account>[primary, viral];

  static Account? byEmail(String? email) {
    if (email == null || email.isEmpty) {
      return null;
    }
    final normalized = email.trim().toLowerCase();
    for (final account in all) {
      if (account.email.toLowerCase() == normalized) {
        return account;
      }
    }
    return null;
  }

  static Account? byName(String? name) {
    if (name == null || name.isEmpty) {
      return null;
    }
    final normalized = name.trim().toLowerCase();
    for (final account in all) {
      if (account.name.toLowerCase() == normalized ||
          account.id.toLowerCase() == normalized) {
        return account;
      }
    }
    return null;
  }

  static String signInEmail(String input) {
    final trimmed = input.trim();
    if (trimmed.contains('@')) {
      return trimmed;
    }
    return byName(trimmed)?.email ?? trimmed;
  }

  static Account profileFor({
    required String uid,
    required String email,
    String? displayName,
  }) {
    final known = byEmail(email) ?? byName(displayName);
    final name = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : known?.name ?? email.split('@').first;
    return Account(id: uid, name: name, email: known?.name ?? email.trim());
  }
}
