import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lang/account/account.dart';
import 'package:lang/account/account_auth.dart';
import 'package:lang/app/lang_app.dart';
import 'package:lang/language/app_language_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const primary = Account(
    id: 'uid-primary',
    name: 'in4tech',
    email: 'in4tech',
  );

  Future<void> pumpSignedOut(
    WidgetTester tester,
    MemoryAccountAuth auth,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = await loadAppLanguageController();
    Account? signedIn;
    await tester.pumpWidget(
      LangApp(
        controller: controller,
        requireSignIn: true,
        accountAuth: auth,
        onSignedIn: (account) => signedIn = account,
      ),
    );
    await tester.pumpAndSettle();
    expect(signedIn, isNull);
  }

  testWidgets('a signed-out launch shows the account page', (tester) async {
    await pumpSignedOut(tester, MemoryAccountAuth());

    expect(find.text('Sign in'), findsWidgets);
    expect(find.byKey(const Key('sign-in-email')), findsOneWidget);
    expect(find.text('Hot search'), findsNothing);
  });

  testWidgets('the primary account can sign in', (tester) async {
    final auth = MemoryAccountAuth(
      passwords: <String, String>{'in4tech@lang.local': 'password123'},
      accounts: <String, Account>{'in4tech@lang.local': primary},
    );
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = await loadAppLanguageController();
    Account? signedIn;
    await tester.pumpWidget(
      LangApp(
        controller: controller,
        requireSignIn: true,
        accountAuth: auth,
        onSignedIn: (account) => signedIn = account,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('sign-in-email')),
      'in4tech',
    );
    await tester.enterText(
      find.byKey(const Key('sign-in-password')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('sign-in-submit')));
    await tester.pumpAndSettle();

    expect(signedIn, primary);
  });
}
