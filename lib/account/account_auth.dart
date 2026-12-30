import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lang/account/account.dart';

abstract class AccountAuth {
  Account? get current;

  Future<Account> signIn({required String email, required String password});

  Future<void> signOut();
}

class FirebaseAccountAuth implements AccountAuth {
  FirebaseAccountAuth({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Account? get current {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      return null;
    }
    return DefaultAccounts.profileFor(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  Future<Account?> restore() async {
    final user = await _auth.authStateChanges().first.timeout(
      const Duration(seconds: 15),
    );
    if (user == null || user.isAnonymous) {
      if (user?.isAnonymous == true) {
        await _auth.signOut();
      }
      return null;
    }
    return _accountFor(user);
  }

  @override
  Future<Account> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: DefaultAccounts.signInEmail(email),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('sign-in returned no user');
    }
    return _accountFor(user);
  }

  @override
  Future<void> signOut() {
    return _auth.signOut();
  }

  Future<Account> _accountFor(User user) async {
    final fallback = DefaultAccounts.profileFor(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
    try {
      final reference = _firestore.collection('accounts').doc(user.uid);
      final snapshot = await reference.get();
      final data = snapshot.data();
      if (data != null) {
        final stored = Account.fromJson(<String, Object?>{
          'id': user.uid,
          'name': data['name'],
          'email': data['email'],
        });
        if (stored != null) {
          return DefaultAccounts.profileFor(
            uid: user.uid,
            email: user.email ?? stored.email,
            displayName: stored.name,
          );
        }
      }
      await reference.set(<String, Object>{
        'name': fallback.name,
        'email': fallback.email,
        'ownerId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      return fallback;
    }
    return fallback;
  }
}

class MemoryAccountAuth implements AccountAuth {
  MemoryAccountAuth({
    Map<String, String>? passwords,
    Map<String, Account>? accounts,
    Account? current,
  }) : _passwords = passwords ?? <String, String>{},
       _accounts = accounts ?? <String, Account>{},
       _current = current;

  final Map<String, String> _passwords;
  final Map<String, Account> _accounts;
  Account? _current;

  @override
  Account? get current => _current;

  @override
  Future<Account> signIn({
    required String email,
    required String password,
  }) async {
    final key = DefaultAccounts.signInEmail(email).toLowerCase();
    if (_passwords[key] != password) {
      throw StateError('invalid credentials');
    }
    final account = _accounts[key];
    if (account == null) {
      throw StateError('unknown account');
    }
    _current = account;
    return account;
  }

  @override
  Future<void> signOut() async {
    _current = null;
  }
}
