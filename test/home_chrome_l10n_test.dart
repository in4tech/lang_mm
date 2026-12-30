import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lang/l10n/app_localizations.dart';

void main() {
  Future<AppLocalizations> load(WidgetTester tester, Locale locale) async {
    late AppLocalizations localizations;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            localizations = AppLocalizations.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return localizations;
  }

  testWidgets('chrome strings match the design in each language', (
    tester,
  ) async {
    final english = await load(tester, const Locale('en'));
    expect(english.statisticsHeading, 'Your vocabulary statistics');
    expect(english.practice, 'Practice');
    expect(english.progressComplete(25), 'The process is 25% complete.');
    expect(english.hotSearch, 'Hot search');
    expect(english.suggestedSets, 'Suggested sets');
    expect(english.suggestedPractice, 'Suggested practice');
    expect(english.saveWord, 'Save');
    expect(english.saveCount(80), '80 saves');
    expect(english.editorDone, 'Done');
    expect(english.editorBack, 'All posts');
    expect(english.editorTitle, 'Title');
    expect(english.editorTitleHint, 'Enter a title...');
    expect(english.editorDescriptionHint, 'Add a description...');
    expect(english.editorImport, 'Import');
    expect(english.editorTerm, 'Term');
    expect(english.editorTermHint, 'Enter term');
    expect(english.editorDefinition, 'Definition');
    expect(english.editorDefinitionHint, 'Enter definition');
    expect(english.editorSentence, 'Sentence');
    expect(english.editorSentenceHint, 'Enter sentence');
    expect(english.editorDetails, 'Details');
    expect(english.editorIpa, 'IPA');
    expect(english.editorIpaHint, 'Enter IPA');
    expect(english.editorSingularPlural, 'Singular - Plural');
    expect(english.editorSingularPluralHint, 'Enter singular and plural');
    expect(english.editorNote, 'Note');
    expect(english.editorNoteHint, 'Enter a note');
    expect(english.editorType, 'Type');
    expect(english.editorChunking, 'Chunking');
    expect(english.editorNoun, 'Noun');
    expect(english.editorVerb, 'Verb');
    expect(english.editorAdj, 'Adj');
    expect(english.editorImageLinkHint, 'Enter image link');
    expect(english.editorAddWord, 'Add new word');
    expect(english.editorAddType, 'Add type');
    expect(english.editorTypeNameHint, 'Enter type');
    expect(english.termRequired, 'Enter a term');
    expect(english.definitionRequired, 'Enter a definition');
    expect(english.titleRequired, 'Enter a title');
    expect(english.newTerm, 'New term');
    expect(english.newFolder, 'New folder');
    expect(english.newFolderHint, 'Enter folder name');
    expect(english.createFolder, 'Create');
    expect(
      english.folderCreateFailed,
      "Couldn't create this folder. Try again.",
    );
    expect(english.cancelAction, 'Cancel');
    expect(english.libraryTitle, 'Your library');
    expect(english.librarySets, 'Flashcard sets');
    expect(english.libraryFolders, 'Folders');
    expect(english.librarySearchHint, 'Search');
    expect(english.libraryTermCount(4), '4 terms');
    expect(english.librarySetCount(2), '2 sets');
    expect(english.libraryEmpty, 'Nothing here yet');
    expect(english.libraryFolderEmpty, 'Add a set and it will show up here.');
    expect(english.addFlashcardSets, 'Add flashcard sets');
    expect(english.addStudyMaterials, 'Add study materials');
    expect(english.addMaterialsRecents, 'Recents');
    expect(english.createNew, 'Create new');
    expect(english.librarySortCreated, 'Created');
    expect(english.librarySortStudied, 'Studied');
    expect(english.librarySearchFolder, 'Search this folder');
    expect(english.libraryStudy, 'Study');
    expect(english.libraryAddSets, 'Add sets');
    expect(english.folderAddTag, 'Add tag');
    expect(english.setAddOrRemoveTags, 'Add or remove tags');
    expect(english.setRemoveFromFolder, 'Remove from folder');
    expect(english.moreOption, 'More option');
    expect(english.folderEdit, 'Edit');
    expect(english.folderShare, 'Share');
    expect(english.folderUnpin, 'Unpin from sidebar');
    expect(english.folderPin, 'Pin to sidebar');
    expect(english.folderSave, 'Save');
    expect(english.folderDelete, 'Delete');
    expect(english.folderDeleteTitle, 'Delete this folder?');
    expect(english.folderDeleteConfirm, 'Delete folder');
    expect(
      english.folderDeleteFailed,
      "Couldn't delete this folder. Try again.",
    );
    expect(english.studyTodayPractice, 'Today practice');
    expect(english.folderPracticeAll, 'Practice all');
    expect(
      english.folderPracticeAllAsk,
      'No words are due today. Do you want to practice all words in this folder?',
    );
    expect(english.folderTodayPracticeEmpty, 'No words are due today.');
    expect(english.studyLearnNew, 'Learn new vocab');
    expect(english.studyFlashcard, 'Flashcard');
    expect(english.quizChooseAnswer, 'Choose an answer');
    expect(english.quizDontKnow, "Don't know?");
    expect(english.quizWrongResult, "No sweat, you're still learning!");
    expect(english.quizTryLater, 'Give this one a try later!');
    expect(english.quizPraiseNice, 'Nice!');
    expect(english.quizPraiseGreat, 'Great job!');
    expect(english.quizPraiseAwesome, 'Awesome!');
    expect(english.quizPraiseGotIt, 'You got it!');
    expect(english.quizPraiseBrilliant, 'Brilliant!');
    expect(english.typingYourAnswer, 'Your answer');
    expect(english.typingHint, 'Type the term');
    expect(english.typingCheck, 'Next');
    expect(english.studyHard, 'Hard');
    expect(english.studyStillLearning, 'Still learning');
    expect(english.studyKnow, 'Know');
    expect(english.studyTrackProgress, 'Track progress');
    expect(english.studyNotYetStudied, 'Not yet studied');
    expect(english.studyStudiedAction, 'Studied');
    expect(english.studyFlipShortcut, 'Press Space or click the card to flip');
    expect(english.studyList, 'Vocabulary list');
    expect(english.studyMastered, 'Mastered');
    expect(english.studyLevelMove(2, 3), 'Lv.2 → Lv.3');
    expect(english.studyLevelMoveFromNew(1), 'New → Lv.1');
    expect(
      english.studyCompleteHeadline,
      'Wow, you know your stuff! You\'ve sorted all the cards.',
    );
    expect(english.studyHowYoureDoing, 'How you\'re doing');
    expect(english.studyNextSteps, 'Next steps');
    expect(english.studyTermsLeft, 'Terms left');
    expect(english.studyPracticeWithQuestions, 'Practice with questions');
    expect(english.studyRestartFlashcards, 'Restart Flashcards');
    expect(english.studyCompleteContinue, 'Continue');
    expect(english.themeLight, 'Light');
    expect(english.themeDark, 'Dark');
    expect(english.menuAchievements, 'Achievements');
    expect(english.menuSettings, 'Settings');
    expect(english.menuLightMode, 'Light mode');
    expect(english.menuDarkMode, 'Dark mode');
    expect(english.menuLogOut, 'Log out');
    expect(english.menuPrivacy, 'Privacy policy');
    expect(english.menuHelp, 'Help and feedback');
    expect(english.wordSearch, 'Search vocabulary');
    expect(english.loadMore, 'Load more');
    expect(english.menuUpgrade, 'Upgrade');

    final vietnamese = await load(tester, const Locale('vi'));
    expect(vietnamese.statisticsHeading, 'Thống kê từ vựng của bạn');
    expect(vietnamese.practice, 'Luyện tập');
    expect(vietnamese.hotSearch, 'Tìm kiếm nổi bật');
    expect(vietnamese.suggestedSets, 'Bộ từ gợi ý');
    expect(vietnamese.suggestedPractice, 'Luyện tập gợi ý');
    expect(vietnamese.saveWord, 'Lưu từ');
    expect(vietnamese.saveCount(80), '80 Lượt lưu');
    expect(vietnamese.editorDone, 'Xong');
    expect(vietnamese.editorBack, 'Tất cả bài viết');
    expect(vietnamese.editorTitle, 'Tiêu đề');
    expect(vietnamese.editorTitleHint, 'Nhập tiêu đề...');
    expect(vietnamese.editorDescriptionHint, 'Thêm mô tả...');
    expect(vietnamese.editorImport, 'Nhập');
    expect(vietnamese.editorTerm, 'Từ');
    expect(vietnamese.editorTermHint, 'Nhập từ');
    expect(vietnamese.editorDefinition, 'Định nghĩa');
    expect(vietnamese.editorDefinitionHint, 'Nhập định nghĩa');
    expect(vietnamese.editorSentence, 'Câu');
    expect(vietnamese.editorSentenceHint, 'Nhập câu');
    expect(vietnamese.editorDetails, 'Chi tiết');
    expect(vietnamese.editorIpa, 'IPA');
    expect(vietnamese.editorIpaHint, 'Nhập IPA');
    expect(vietnamese.editorSingularPlural, 'Số ít - Số nhiều');
    expect(vietnamese.editorSingularPluralHint, 'Nhập số ít và số nhiều');
    expect(vietnamese.editorNote, 'Ghi chú');
    expect(vietnamese.editorNoteHint, 'Nhập ghi chú');
    expect(vietnamese.editorType, 'Loại');
    expect(vietnamese.editorChunking, 'Chunking');
    expect(vietnamese.editorNoun, 'Danh từ');
    expect(vietnamese.editorVerb, 'Động từ');
    expect(vietnamese.editorAdj, 'Tính từ');
    expect(vietnamese.editorImageLinkHint, 'Nhập link ảnh');
    expect(vietnamese.editorAddWord, 'Thêm từ mới');
    expect(vietnamese.editorAddType, 'Thêm loại');
    expect(vietnamese.editorTypeNameHint, 'Nhập loại');
    expect(vietnamese.termRequired, 'Hãy nhập từ');
    expect(vietnamese.definitionRequired, 'Hãy nhập định nghĩa');
    expect(vietnamese.titleRequired, 'Hãy nhập tiêu đề');
    expect(vietnamese.newTerm, 'Từ mới');
    expect(vietnamese.newFolder, 'Thư mục mới');
    expect(vietnamese.newFolderHint, 'Nhập tên thư mục');
    expect(vietnamese.createFolder, 'Tạo');
    expect(
      vietnamese.folderCreateFailed,
      'Không tạo được thư mục này. Thử lại.',
    );
    expect(vietnamese.cancelAction, 'Hủy');
    expect(vietnamese.libraryTitle, 'Thư viện của bạn');
    expect(vietnamese.librarySets, 'Bộ từ');
    expect(vietnamese.libraryFolders, 'Thư mục');
    expect(vietnamese.librarySearchHint, 'Tìm kiếm');
    expect(vietnamese.libraryTermCount(4), '4 từ');
    expect(vietnamese.librarySetCount(2), '2 bộ từ');
    expect(vietnamese.libraryEmpty, 'Chưa có gì ở đây');
    expect(
      vietnamese.libraryFolderEmpty,
      'Thêm một bộ từ, nó sẽ hiện ở đây.',
    );
    expect(vietnamese.addFlashcardSets, 'Thêm bộ từ');
    expect(vietnamese.addStudyMaterials, 'Thêm tài liệu học');
    expect(vietnamese.addMaterialsRecents, 'Gần đây');
    expect(vietnamese.createNew, 'Tạo mới');
    expect(vietnamese.librarySortCreated, 'Đã tạo');
    expect(vietnamese.librarySortStudied, 'Đã học');
    expect(vietnamese.librarySearchFolder, 'Tìm trong thư mục này');
    expect(vietnamese.libraryStudy, 'Học');
    expect(vietnamese.libraryAddSets, 'Thêm bộ từ');
    expect(vietnamese.folderAddTag, 'Thêm thẻ');
    expect(vietnamese.setAddOrRemoveTags, 'Thêm hoặc xóa thẻ');
    expect(vietnamese.setRemoveFromFolder, 'Xóa khỏi thư mục');
    expect(vietnamese.moreOption, 'Thêm tùy chọn');
    expect(vietnamese.folderEdit, 'Sửa');
    expect(vietnamese.folderShare, 'Chia sẻ');
    expect(vietnamese.folderUnpin, 'Bỏ ghim khỏi thanh bên');
    expect(vietnamese.folderPin, 'Ghim vào thanh bên');
    expect(vietnamese.folderSave, 'Lưu');
    expect(vietnamese.folderDelete, 'Xóa');
    expect(vietnamese.folderDeleteTitle, 'Xóa thư mục này?');
    expect(vietnamese.folderDeleteConfirm, 'Xóa thư mục');
    expect(
      vietnamese.folderDeleteFailed,
      'Không xóa được thư mục này. Thử lại.',
    );
    expect(vietnamese.studyTodayPractice, 'Luyện hôm nay');
    expect(vietnamese.folderPracticeAll, 'Ôn tất cả');
    expect(
      vietnamese.folderPracticeAllAsk,
      'Hôm nay không có từ nào cần ôn. Bạn có muốn ôn lại hết các từ có trong folder không?',
    );
    expect(
      vietnamese.folderTodayPracticeEmpty,
      'Hôm nay không có từ nào cần ôn.',
    );
    expect(vietnamese.studyLearnNew, 'Học từ mới');
    expect(vietnamese.studyFlashcard, 'Thẻ học');
    expect(vietnamese.quizChooseAnswer, 'Chọn một đáp án');
    expect(vietnamese.quizDontKnow, 'Không biết?');
    expect(vietnamese.quizWrongResult, 'Không sao, bạn vẫn đang học!');
    expect(vietnamese.quizTryLater, 'Hãy thử từ này sau!');
    expect(vietnamese.quizPraiseNice, 'Tuyệt!');
    expect(vietnamese.quizPraiseGreat, 'Giỏi lắm!');
    expect(vietnamese.quizPraiseAwesome, 'Xuất sắc!');
    expect(vietnamese.quizPraiseGotIt, 'Đúng rồi!');
    expect(vietnamese.quizPraiseBrilliant, 'Quá đỉnh!');
    expect(vietnamese.typingYourAnswer, 'Câu trả lời của bạn');
    expect(vietnamese.typingHint, 'Gõ từ');
    expect(vietnamese.typingCheck, 'Tiếp theo');
    expect(vietnamese.studyHard, 'Khó');
    expect(vietnamese.studyStillLearning, 'Đang học');
    expect(vietnamese.studyKnow, 'Đã biết');
    expect(vietnamese.studyTrackProgress, 'Theo dõi tiến độ');
    expect(vietnamese.studyNotYetStudied, 'Chưa học');
    expect(vietnamese.studyStudiedAction, 'Đã học');
    expect(vietnamese.studyFlipShortcut, 'Nhấn Space hoặc nhấn thẻ để lật');
    expect(vietnamese.studyList, 'Danh sách từ');
    expect(vietnamese.studyMastered, 'Đã thuộc');
    expect(vietnamese.studyLevelMove(2, 3), 'Lv.2 → Lv.3');
    expect(vietnamese.studyLevelMoveFromNew(1), 'Mới → Lv.1');
    expect(vietnamese.themeLight, 'Sáng');
    expect(vietnamese.themeDark, 'Tối');
    expect(vietnamese.menuAchievements, 'Thành tích');
    expect(vietnamese.menuSettings, 'Cài đặt');
    expect(vietnamese.menuLightMode, 'Chế độ sáng');
    expect(vietnamese.menuDarkMode, 'Chế độ tối');
    expect(vietnamese.menuLogOut, 'Đăng xuất');
    expect(vietnamese.menuPrivacy, 'Chính sách quyền riêng tư');
    expect(vietnamese.menuHelp, 'Trợ giúp và phản hồi');
    expect(vietnamese.wordSearch, 'Tìm kiếm từ vựng');
    expect(vietnamese.loadMore, 'Xem thêm');
    expect(vietnamese.menuUpgrade, 'Nâng cấp');

    final german = await load(tester, const Locale('de'));
    expect(german.statisticsHeading, 'Deine Vokabelstatistik');
    expect(german.practice, 'Üben');
    expect(german.hotSearch, 'Beliebte Suche');
    expect(german.suggestedSets, 'Vorgeschlagene Sets');
    expect(german.suggestedPractice, 'Vorgeschlagenes Üben');
    expect(german.saveWord, 'Speichern');
    expect(german.saveCount(80), '80 Mal gespeichert');
    expect(german.editorDone, 'Fertig');
    expect(german.editorBack, 'Alle Beiträge');
    expect(german.editorTitle, 'Titel');
    expect(german.editorTitleHint, 'Titel eingeben...');
    expect(german.editorDescriptionHint, 'Beschreibung hinzufügen...');
    expect(german.editorImport, 'Importieren');
    expect(german.editorTerm, 'Begriff');
    expect(german.editorTermHint, 'Begriff eingeben');
    expect(german.editorDefinition, 'Definition');
    expect(german.editorDefinitionHint, 'Definition eingeben');
    expect(german.editorSentence, 'Satz');
    expect(german.editorSentenceHint, 'Satz eingeben');
    expect(german.editorDetails, 'Details');
    expect(german.editorIpa, 'IPA');
    expect(german.editorIpaHint, 'IPA eingeben');
    expect(german.editorSingularPlural, 'Singular - Plural');
    expect(german.editorSingularPluralHint, 'Singular und Plural eingeben');
    expect(german.editorNote, 'Notiz');
    expect(german.editorNoteHint, 'Notiz eingeben');
    expect(german.editorType, 'Typ');
    expect(german.editorChunking, 'Chunking');
    expect(german.editorNoun, 'Nomen');
    expect(german.editorVerb, 'Verb');
    expect(german.editorAdj, 'Adjektiv');
    expect(german.editorImageLinkHint, 'Bildlink eingeben');
    expect(german.editorAddWord, 'Neues Wort hinzufügen');
    expect(german.editorAddType, 'Typ hinzufügen');
    expect(german.editorTypeNameHint, 'Typ eingeben');
    expect(german.termRequired, 'Begriff eingeben');
    expect(german.definitionRequired, 'Definition eingeben');
    expect(german.titleRequired, 'Titel eingeben');
    expect(german.newTerm, 'Neuer Begriff');
    expect(german.newFolder, 'Neuer Ordner');
    expect(german.newFolderHint, 'Ordnernamen eingeben');
    expect(german.createFolder, 'Erstellen');
    expect(
      german.folderCreateFailed,
      'Dieser Ordner konnte nicht erstellt werden. Bitte erneut versuchen.',
    );
    expect(german.cancelAction, 'Abbrechen');
    expect(german.libraryTitle, 'Deine Bibliothek');
    expect(german.librarySets, 'Sets');
    expect(german.libraryFolders, 'Ordner');
    expect(german.librarySearchHint, 'Suchen');
    expect(german.libraryTermCount(4), '4 Begriffe');
    expect(german.librarySetCount(2), '2 Sets');
    expect(german.libraryEmpty, 'Noch nichts hier');
    expect(
      german.libraryFolderEmpty,
      'Füge ein Set hinzu, dann erscheint es hier.',
    );
    expect(german.addFlashcardSets, 'Sets hinzufügen');
    expect(german.addStudyMaterials, 'Lernmaterial hinzufügen');
    expect(german.addMaterialsRecents, 'Zuletzt');
    expect(german.createNew, 'Neu erstellen');
    expect(german.librarySortCreated, 'Erstellt');
    expect(german.librarySortStudied, 'Gelernt');
    expect(german.librarySearchFolder, 'Diesen Ordner durchsuchen');
    expect(german.libraryStudy, 'Lernen');
    expect(german.libraryAddSets, 'Sets hinzufügen');
    expect(german.folderAddTag, 'Tag hinzufügen');
    expect(german.setAddOrRemoveTags, 'Tags hinzufügen oder entfernen');
    expect(german.setRemoveFromFolder, 'Aus Ordner entfernen');
    expect(german.moreOption, 'Weitere Optionen');
    expect(german.folderEdit, 'Bearbeiten');
    expect(german.folderShare, 'Teilen');
    expect(german.folderUnpin, 'Von der Seitenleiste lösen');
    expect(german.folderPin, 'An Seitenleiste anheften');
    expect(german.folderSave, 'Speichern');
    expect(german.folderDelete, 'Löschen');
    expect(german.folderDeleteTitle, 'Diesen Ordner löschen?');
    expect(german.folderDeleteConfirm, 'Ordner löschen');
    expect(
      german.folderDeleteFailed,
      'Dieser Ordner konnte nicht gelöscht werden. Bitte erneut versuchen.',
    );
    expect(german.studyTodayPractice, 'Heute üben');
    expect(german.folderPracticeAll, 'Alles üben');
    expect(
      german.folderPracticeAllAsk,
      'Heute sind keine Wörter fällig. Möchtest du alle Wörter in diesem Ordner üben?',
    );
    expect(german.folderTodayPracticeEmpty, 'Heute sind keine Wörter fällig.');
    expect(german.studyLearnNew, 'Neue Vokabeln lernen');
    expect(german.studyFlashcard, 'Karteikarte');
    expect(german.quizChooseAnswer, 'Wähle eine Antwort');
    expect(german.quizDontKnow, 'Weiß nicht?');
    expect(german.quizWrongResult, 'Kein Problem, du lernst noch!');
    expect(german.quizTryLater, 'Versuch es später noch einmal!');
    expect(german.quizPraiseNice, 'Super!');
    expect(german.quizPraiseGreat, 'Gut gemacht!');
    expect(german.quizPraiseAwesome, 'Stark!');
    expect(german.quizPraiseGotIt, 'Richtig!');
    expect(german.quizPraiseBrilliant, 'Brillant!');
    expect(german.typingYourAnswer, 'Deine Antwort');
    expect(german.typingHint, 'Begriff eingeben');
    expect(german.typingCheck, 'Weiter');
    expect(german.studyHard, 'Schwer');
    expect(german.studyStillLearning, 'Noch am Lernen');
    expect(german.studyKnow, 'Gewusst');
    expect(german.studyTrackProgress, 'Fortschritt verfolgen');
    expect(german.studyNotYetStudied, 'Noch nicht gelernt');
    expect(german.studyStudiedAction, 'Gelernt');
    expect(
      german.studyFlipShortcut,
      'Leertaste drücken oder auf die Karte klicken zum Umdrehen',
    );
    expect(german.studyList, 'Vokabelliste');
    expect(german.studyMastered, 'Gemeistert');
    expect(german.studyLevelMove(2, 3), 'Lv.2 → Lv.3');
    expect(german.studyLevelMoveFromNew(1), 'Neu → Lv.1');
    expect(german.themeLight, 'Hell');
    expect(german.themeDark, 'Dunkel');
    expect(german.menuAchievements, 'Erfolge');
    expect(german.menuSettings, 'Einstellungen');
    expect(german.menuLightMode, 'Heller Modus');
    expect(german.menuDarkMode, 'Dunkler Modus');
    expect(german.menuLogOut, 'Abmelden');
    expect(german.menuPrivacy, 'Datenschutz');
    expect(german.menuHelp, 'Hilfe und Feedback');
    expect(german.wordSearch, 'Vokabeln suchen');
    expect(german.loadMore, 'Mehr laden');
    expect(german.menuUpgrade, 'Upgrade');
    expect(german.homeTitle, 'Flutter-Demo-Startseite');
    expect(german.missingTranslationProbe, 'Missing translation probe');
  });
}
