import 'package:flutter_test/flutter_test.dart';
import 'package:lang/library/vocabulary_library.dart';
import 'package:lang/library/vocabulary_library_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('each account keeps its own library', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final primary = SharedPreferencesVocabularyLibraryStore(
      preferences,
      accountId: 'uid-primary',
    );
    final learner = SharedPreferencesVocabularyLibraryStore(
      preferences,
      accountId: 'uid-learner',
    );

    await primary.write(
      const VocabularyLibrary(
        folders: <VocabularyFolder>[
          VocabularyFolder(name: 'My vocab', sets: <String>['German A1']),
        ],
      ),
    );
    await learner.write(
      const VocabularyLibrary(
        folders: <VocabularyFolder>[
          VocabularyFolder(name: 'Travel', sets: <String>[]),
        ],
      ),
    );

    expect((await primary.read()).folders.single.name, 'My vocab');
    expect((await learner.read()).folders.single.name, 'Travel');
    expect(
      preferences.getString(VocabularyLibraryStore.storageKey),
      isNull,
    );
  });
}
