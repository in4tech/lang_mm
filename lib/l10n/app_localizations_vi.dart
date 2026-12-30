// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get homeTitle => 'Trang chủ bản demo Flutter';

  @override
  String get counterMessage => 'Bạn đã nhấn nút này bấy nhiêu lần:';

  @override
  String get incrementAction => 'Tăng';

  @override
  String get missingTranslationProbe => 'Missing translation probe';

  @override
  String get statisticsHeading => 'Thống kê từ vựng của bạn';

  @override
  String get searchHint => 'Tìm từ vựng...';

  @override
  String get newVocab => 'Từ mới';

  @override
  String get newTerm => 'Từ mới';

  @override
  String get newFolder => 'Thư mục mới';

  @override
  String get newFolderHint => 'Nhập tên thư mục';

  @override
  String get createFolder => 'Tạo';

  @override
  String get folderCreateFailed => 'Không tạo được thư mục này. Thử lại.';

  @override
  String get cancelAction => 'Hủy';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navLibrary => 'Thư viện';

  @override
  String get libraryTitle => 'Thư viện của bạn';

  @override
  String get librarySets => 'Bộ từ';

  @override
  String get libraryFolders => 'Thư mục';

  @override
  String get librarySearchHint => 'Tìm kiếm';

  @override
  String libraryTermCount(int count) {
    return '$count từ';
  }

  @override
  String librarySetCount(int count) {
    return '$count bộ từ';
  }

  @override
  String get libraryEmpty => 'Chưa có gì ở đây';

  @override
  String get libraryFolderEmpty => 'Thêm một bộ từ, nó sẽ hiện ở đây.';

  @override
  String get addFlashcardSets => 'Thêm bộ từ';

  @override
  String get addStudyMaterials => 'Thêm tài liệu học';

  @override
  String get addMaterialsRecents => 'Gần đây';

  @override
  String get createNew => 'Tạo mới';

  @override
  String get navNotification => 'Thông báo';

  @override
  String get vocabularySet => 'Bộ từ vựng của bạn';

  @override
  String get setOfWords => 'Bộ từ';

  @override
  String get allLabel => 'Tất cả';

  @override
  String get allVocabulary => 'Tất cả từ vựng';

  @override
  String get wordsLearned => 'Từ đã học';

  @override
  String get wordsNotLearned => 'Từ chưa học';

  @override
  String get wordSearch => 'Tìm kiếm từ vựng';

  @override
  String get loadMore => 'Xem thêm';

  @override
  String get levelMastered => 'Lv.6 - Thành thạo';

  @override
  String get levelGood => 'Lv.5 - Tốt';

  @override
  String get levelFamiliar => 'Lv.4 - Quen';

  @override
  String get levelLearning => 'Lv.3 - Đang học';

  @override
  String get levelHard => 'Lv.2 - Khó';

  @override
  String get levelForgot => 'Lv.1 - Quên';

  @override
  String get todaysVocabulary => 'Từ vựng hôm nay';

  @override
  String get practice => 'Luyện tập';

  @override
  String get recent => 'Gần đây';

  @override
  String get librarySortCreated => 'Đã tạo';

  @override
  String get librarySortStudied => 'Đã học';

  @override
  String get librarySearchFolder => 'Tìm trong thư mục này';

  @override
  String get libraryStudy => 'Học';

  @override
  String get libraryAddSets => 'Thêm bộ từ';

  @override
  String get folderAddTag => 'Thêm thẻ';

  @override
  String get setAddOrRemoveTags => 'Thêm hoặc xóa thẻ';

  @override
  String get setRemoveFromFolder => 'Xóa khỏi thư mục';

  @override
  String get moreOption => 'Thêm tùy chọn';

  @override
  String get folderEdit => 'Sửa';

  @override
  String get folderShare => 'Chia sẻ';

  @override
  String get folderUnpin => 'Bỏ ghim khỏi thanh bên';

  @override
  String get folderPin => 'Ghim vào thanh bên';

  @override
  String get folderSave => 'Lưu';

  @override
  String get folderDelete => 'Xóa';

  @override
  String get folderDeleteTitle => 'Xóa thư mục này?';

  @override
  String get folderDeleteBody =>
      'Thư mục sẽ bị xóa vĩnh viễn, nhưng bạn vẫn tìm thấy các mục của nó trong thư viện.';

  @override
  String get folderDeleteConfirm => 'Xóa thư mục';

  @override
  String get folderDeleteFailed => 'Không xóa được thư mục này. Thử lại.';

  @override
  String get studyTodayPractice => 'Luyện hôm nay';

  @override
  String get folderPracticeAll => 'Ôn tất cả';

  @override
  String get folderPracticeAllAsk =>
      'Hôm nay không có từ nào cần ôn. Bạn có muốn ôn lại hết các từ có trong folder không?';

  @override
  String get folderTodayPracticeEmpty => 'Hôm nay không có từ nào cần ôn.';

  @override
  String get studyPracticeAlert =>
      'Bạn đang trong buổi luyện tập. Bạn có muốn thoát không?';

  @override
  String get studyPracticeStay => 'Ở lại';

  @override
  String get studyPracticeLeave => 'Thoát';

  @override
  String get studyPracticeOk => 'Đóng';

  @override
  String get studyLearnNew => 'Học từ mới';

  @override
  String get studyRandom => 'Ngẫu nhiên';

  @override
  String get studyFlashcard => 'Thẻ học';

  @override
  String get studyQuiz => 'Quiz';

  @override
  String get quizChooseAnswer => 'Chọn một đáp án';

  @override
  String get quizDontKnow => 'Không biết?';

  @override
  String get quizWrongResult => 'Không sao, bạn vẫn đang học!';

  @override
  String get quizTryLater => 'Hãy thử từ này sau!';

  @override
  String get quizPraiseNice => 'Tuyệt!';

  @override
  String get quizPraiseGreat => 'Giỏi lắm!';

  @override
  String get quizPraiseAwesome => 'Xuất sắc!';

  @override
  String get quizPraiseGotIt => 'Đúng rồi!';

  @override
  String get quizPraiseBrilliant => 'Quá đỉnh!';

  @override
  String get studyTyping => 'Gõ từ';

  @override
  String get typingYourAnswer => 'Câu trả lời của bạn';

  @override
  String get typingHint => 'Gõ từ';

  @override
  String get typingCheck => 'Tiếp theo';

  @override
  String get studyHard => 'Khó';

  @override
  String get studyFamiliar => 'Quen';

  @override
  String get studyEasy => 'Dễ';

  @override
  String get studyShortcut => 'Mẹo';

  @override
  String get studyTapForMeaning => 'Chạm vào thẻ để xem nghĩa';

  @override
  String get studyTrackProgress => 'Theo dõi tiến độ';

  @override
  String get studyNotYetStudied => 'Chưa học';

  @override
  String get studyStudiedAction => 'Đã học';

  @override
  String get studyFlipShortcut => 'Nhấn Space hoặc nhấn thẻ để lật';

  @override
  String get studyKnow => 'Đã biết';

  @override
  String get studyList => 'Danh sách từ';

  @override
  String get studyStillLearning => 'Đang học';

  @override
  String get studyMastered => 'Đã thuộc';

  @override
  String get studyCompleteTitle => 'Chúc mừng!';

  @override
  String get studyCompleteHeadline =>
      'Wow, bạn giỏi thật! Bạn đã xếp xong mọi thẻ.';

  @override
  String get studyCompleteOne => 'Bạn đã hoàn thành 1 từ.';

  @override
  String studyCompleteMany(int count) {
    return 'Bạn đã hoàn thành $count từ.';
  }

  @override
  String get studyCompleteDone => 'Xong';

  @override
  String get studyCompleteContinue => 'Tiếp tục';

  @override
  String get studyHowYoureDoing => 'Bạn đang học thế nào';

  @override
  String get studyNextSteps => 'Bước tiếp theo';

  @override
  String get studyTermsLeft => 'Từ còn lại';

  @override
  String get studyPracticeWithQuestions => 'Luyện với câu hỏi';

  @override
  String get studyRestartFlashcards => 'Chơi lại flashcard';

  @override
  String studyLevelMove(int from, int to) {
    return 'Lv.$from → Lv.$to';
  }

  @override
  String studyLevelMoveFromNew(int to) {
    return 'Mới → Lv.$to';
  }

  @override
  String progressComplete(int percent) {
    return 'Tiến trình đã hoàn thành $percent%.';
  }

  @override
  String get continueAction => 'Tiếp tục';

  @override
  String get hotSearch => 'Tìm kiếm nổi bật';

  @override
  String get suggestedSets => 'Bộ từ gợi ý';

  @override
  String get suggestedPractice => 'Luyện tập gợi ý';

  @override
  String get saveWord => 'Lưu từ';

  @override
  String saveCount(int count) {
    return '$count Lượt lưu';
  }

  @override
  String get editorDone => 'Xong';

  @override
  String get editorBack => 'Tất cả bài viết';

  @override
  String get editorTitle => 'Tiêu đề';

  @override
  String get editorTitleHint => 'Nhập tiêu đề...';

  @override
  String get editorDescriptionHint => 'Thêm mô tả...';

  @override
  String get editorImport => 'Nhập';

  @override
  String get editorTerm => 'Từ';

  @override
  String get editorTermHint => 'Nhập từ';

  @override
  String get editorDefinition => 'Định nghĩa';

  @override
  String get editorDefinitionHint => 'Nhập định nghĩa';

  @override
  String get editorSentence => 'Câu';

  @override
  String get editorSentenceHint => 'Nhập câu';

  @override
  String get editorDetails => 'Chi tiết';

  @override
  String get editorIpa => 'IPA';

  @override
  String get editorIpaHint => 'Nhập IPA';

  @override
  String get editorSingularPlural => 'Số ít - Số nhiều';

  @override
  String get editorSingularPluralHint => 'Nhập số ít và số nhiều';

  @override
  String get editorNote => 'Ghi chú';

  @override
  String get editorNoteHint => 'Nhập ghi chú';

  @override
  String get editorType => 'Loại';

  @override
  String get editorChunking => 'Chunking';

  @override
  String get editorNoun => 'Danh từ';

  @override
  String get editorVerb => 'Động từ';

  @override
  String get editorAdj => 'Tính từ';

  @override
  String get editorImageLinkHint => 'Nhập link ảnh';

  @override
  String get editorAddWord => 'Thêm từ mới';

  @override
  String get editorAddType => 'Thêm loại';

  @override
  String get editorTypeNameHint => 'Nhập loại';

  @override
  String get termRequired => 'Hãy nhập từ';

  @override
  String get termDuplicate => 'Từ này đã có trong bộ từ.';

  @override
  String get definitionRequired => 'Hãy nhập định nghĩa';

  @override
  String get titleRequired => 'Hãy nhập tiêu đề';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get menuAchievements => 'Thành tích';

  @override
  String get menuSettings => 'Cài đặt';

  @override
  String get menuLightMode => 'Chế độ sáng';

  @override
  String get menuDarkMode => 'Chế độ tối';

  @override
  String get menuLogOut => 'Đăng xuất';

  @override
  String get menuPrivacy => 'Chính sách quyền riêng tư';

  @override
  String get menuHelp => 'Trợ giúp và phản hồi';

  @override
  String get menuUpgrade => 'Nâng cấp';

  @override
  String get signInTitle => 'Đăng nhập';

  @override
  String get signInSubtitle =>
      'Dùng tài khoản của bạn để mở phần từ vựng đã lưu.';

  @override
  String get signInEmail => 'Tài khoản';

  @override
  String get signInPassword => 'Mật khẩu';

  @override
  String get signInAction => 'Đăng nhập';

  @override
  String get signInMissing => 'Nhập tài khoản và mật khẩu.';

  @override
  String get signInFailed => 'Tài khoản hoặc mật khẩu không đúng.';
}
