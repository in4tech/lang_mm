import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:lang/account/account.dart';
import 'package:lang/account/account_auth.dart';
import 'package:lang/app/lang_app.dart';
import 'package:lang/firebase_options.dart';
import 'package:lang/language/app_language_controller.dart';
import 'package:lang/library/device_library.dart';
import 'package:lang/library/firestore_vocabulary_set_store.dart';
import 'package:lang/library/study_progress.dart';
import 'package:lang/library/vocabulary_library.dart';
import 'package:lang/library/vocabulary_library_store.dart';
import 'package:lang/library/vocabulary_set.dart';
import 'package:lang/theme/app_theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final controller = await loadAppLanguageController();
  final themeController = await loadAppThemeController();
  runApp(
    LangSession(
      controller: controller,
      themeController: themeController,
    ),
  );
}

class LangSession extends StatefulWidget {
  const LangSession({
    super.key,
    required this.controller,
    required this.themeController,
  });

  final AppLanguageController controller;
  final AppThemeController themeController;

  @override
  State<LangSession> createState() => _LangSessionState();
}

class _LangSessionState extends State<LangSession> {
  final _auth = FirebaseAccountAuth();
  Account? _account;
  VocabularyLibrary _library = VocabularyLibrary.empty;
  VocabularySetStore? _store;
  StudyProgressStore? _studyProgress;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final account = await _auth.restore();
      if (account == null) {
        if (!mounted) {
          return;
        }
        setState(() {
          _account = null;
          _ready = true;
        });
        return;
      }
      await _openAccount(account);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _account = null;
        _ready = true;
      });
    }
  }

  Future<void> _openAccount(Account account) async {
    final opened = await _openAccountLibrary(account.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _account = account;
      _library = opened.library;
      _store = opened.store;
      _studyProgress = opened.studyProgress;
      _ready = true;
    });
  }

  Future<void> _signOut() async {
    await _auth.signOut();
    if (!mounted) {
      return;
    }
    setState(() {
      _account = null;
      _library = VocabularyLibrary.empty;
      _store = null;
      _studyProgress = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return LangApp(
        controller: widget.controller,
        themeController: widget.themeController,
        loading: true,
      );
    }
    return LangApp(
      controller: widget.controller,
      themeController: widget.themeController,
      library: _library,
      setStore: _store,
      studyProgress: _studyProgress,
      account: _account,
      accountAuth: _auth,
      requireSignIn: true,
      onSignedIn: _openAccount,
      onLogOut: _signOut,
    );
  }
}

class _OpenedLibrary {
  const _OpenedLibrary({
    required this.library,
    required this.store,
    this.studyProgress,
  });

  final VocabularyLibrary library;
  final VocabularySetStore? store;
  final StudyProgressStore? studyProgress;
}

Future<_OpenedLibrary> _openAccountLibrary(String ownerId) async {
  try {
    final cloudStore = FirestoreVocabularySetStore(ownerId: ownerId);
    final preferences = await SharedPreferences.getInstance();
    final libraryStore = SharedPreferencesVocabularyLibraryStore(
      preferences,
      accountId: ownerId,
    );
    final local = await libraryStore.read();
    final library = await libraryForDevice(
      local: local,
      readCloud: cloudStore.loadLibrary,
      store: cloudStore,
      removedFolderIds: libraryStore.removedFolderIds(),
    );
    if (!identical(library, local)) {
      await libraryStore.write(library);
    }
    return _OpenedLibrary(
      library: library,
      store: cloudStore,
      studyProgress: FirestoreStudyProgressStore(ownerId: ownerId),
    );
  } catch (_) {
    final local = await loadVocabularyLibrary(accountId: ownerId);
    return _OpenedLibrary(library: local, store: null);
  }
}
