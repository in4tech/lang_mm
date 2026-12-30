import 'package:flutter_test/flutter_test.dart';
import 'package:lang/account/account.dart';
import 'package:lang/account/account_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SharedPreferencesAccountStore> open(
    Map<String, Object> values,
  ) async {
    SharedPreferences.setMockInitialValues(values);
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesAccountStore(preferences);
  }

  test('a fresh store exposes the two default accounts', () async {
    final store = await open(<String, Object>{});

    final accounts = await store.read();

    expect(accounts, DefaultAccounts.all);
    expect(accounts.map((account) => account.id), <String>[
      'in4tech',
      'viral',
    ]);
  });

  test('ensureDefaults writes both accounts and selects the primary', () async {
    final store = await open(<String, Object>{});

    await store.ensureDefaults();

    final preferences = await SharedPreferences.getInstance();
    final accounts = await store.read();
    expect(accounts.map((account) => account.email), <String>[
      'in4tech@lang.local',
      'viral@lang.local',
    ]);
    expect(
      preferences.getString(AccountStore.selectedKey),
      DefaultAccounts.primary.id,
    );
  });

  test('ensureDefaults keeps a stored extra account', () async {
    final store = await open(<String, Object>{
      AccountStore.accountsKey:
          '[{"id":"studio","name":"studio","email":"studio@lang.local"}]',
      AccountStore.selectedKey: 'studio',
    });

    await store.ensureDefaults();

    final accounts = await store.read();
    expect(accounts.map((account) => account.id), <String>[
      'in4tech',
      'viral',
      'studio',
    ]);
    expect(await store.readSelectedId(), 'studio');
  });
}
