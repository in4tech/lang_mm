import 'dart:convert';

import 'package:lang/account/account.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AccountStore {
  static const accountsKey = 'accounts';
  static const selectedKey = 'account_selected';

  Future<List<Account>> read();

  Future<void> write(List<Account> accounts);

  Future<String?> readSelectedId();

  Future<void> writeSelectedId(String id);
}

class SharedPreferencesAccountStore implements AccountStore {
  SharedPreferencesAccountStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<List<Account>> read() async {
    final raw = _preferences.getString(AccountStore.accountsKey);
    final stored = _decode(raw);
    if (stored.isEmpty) {
      return DefaultAccounts.all;
    }
    return _withDefaults(stored);
  }

  @override
  Future<void> write(List<Account> accounts) {
    return _preferences.setString(
      AccountStore.accountsKey,
      jsonEncode(<Object>[
        for (final account in _withDefaults(accounts)) account.toJson(),
      ]),
    );
  }

  Future<void> ensureDefaults() async {
    final raw = _preferences.getString(AccountStore.accountsKey);
    final stored = _decode(raw);
    final seeded = _withDefaults(stored);
    final missingDefault = seeded.length != stored.length;
    if (raw == null || missingDefault) {
      await write(seeded);
    }
    final selected = await readSelectedId();
    if (selected == null || !seeded.any((account) => account.id == selected)) {
      await writeSelectedId(DefaultAccounts.primary.id);
    }
  }

  @override
  Future<String?> readSelectedId() async {
    return _preferences.getString(AccountStore.selectedKey);
  }

  @override
  Future<void> writeSelectedId(String id) {
    return _preferences.setString(AccountStore.selectedKey, id);
  }

  List<Account> _withDefaults(List<Account> stored) {
    final byId = <String, Account>{
      for (final account in stored) account.id: account,
    };
    for (final account in DefaultAccounts.all) {
      byId.putIfAbsent(account.id, () => account);
    }
    return <Account>[
      for (final account in DefaultAccounts.all) byId.remove(account.id)!,
      ...byId.values,
    ];
  }

  List<Account> _decode(String? raw) {
    if (raw == null) {
      return const <Account>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <Account>[];
      }
      return <Account>[
        for (final item in decoded)
          if (Account.fromJson(item) case final account?) account,
      ];
    } catch (_) {
      return const <Account>[];
    }
  }
}

class UnavailableAccountStore implements AccountStore {
  const UnavailableAccountStore();

  @override
  Future<List<Account>> read() async => DefaultAccounts.all;

  @override
  Future<void> write(List<Account> accounts) async {}

  @override
  Future<String?> readSelectedId() async => DefaultAccounts.primary.id;

  @override
  Future<void> writeSelectedId(String id) async {}
}
