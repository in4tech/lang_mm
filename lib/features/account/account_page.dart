import 'package:flutter/material.dart';
import 'package:lang/account/account.dart';
import 'package:lang/account/account_auth.dart';
import 'package:lang/l10n/app_localizations.dart';
import 'package:lang/theme/home_palette.dart';
import 'package:lang/theme/home_text.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.auth,
    required this.onSignedIn,
  });

  final AccountAuth auth;
  final ValueChanged<Account> onSignedIn;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final localizations = AppLocalizations.of(context);
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = localizations.signInMissing);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await widget.auth.signIn(
        email: email,
        password: password,
      );
      if (!mounted) {
        return;
      }
      widget.onSignedIn(account);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = localizations.signInFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    final text = HomeText.of(context);
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: colors.page,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  localizations.signInTitle,
                  style: text.title,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.signInSubtitle,
                  style: text.body.copyWith(color: colors.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                TextField(
                  key: const Key('sign-in-email'),
                  controller: _email,
                  enabled: !_busy,
                  keyboardType: TextInputType.text,
                  autofillHints: const [AutofillHints.username],
                  decoration: InputDecoration(
                    labelText: localizations.signInEmail,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('sign-in-password'),
                  controller: _password,
                  enabled: !_busy,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: localizations.signInPassword,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    key: const Key('sign-in-error'),
                    style: text.caption.copyWith(color: colors.practice),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    key: const Key('sign-in-submit'),
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.newVocab,
                      foregroundColor: colors.onAccent,
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(localizations.signInAction),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
