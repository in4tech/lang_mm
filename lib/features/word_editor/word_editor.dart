import 'package:flutter/material.dart';
import 'package:lang/features/word_editor/sentence_format.dart';
import 'package:lang/library/vocabulary_set.dart';
import 'package:lang/l10n/app_localizations.dart';
import 'package:lang/theme/home_palette.dart';
import 'package:lang/theme/home_text.dart';

const _requiredColor = Color(0xFFD92D20);

class WordEditor extends StatefulWidget {
  const WordEditor({
    super.key,
    this.onClose,
    this.setStore,
    this.initialSet,
    this.existingSets = const <VocabularySet>[],
    this.focusWordIndex,
    this.onWordsUpdated,
  });

  final VoidCallback? onClose;
  final VocabularySetStore? setStore;
  final VocabularySet? initialSet;
  final List<VocabularySet> existingSets;
  final int? focusWordIndex;
  final ValueChanged<VocabularySet>? onWordsUpdated;

  @override
  State<WordEditor> createState() => _WordEditorState();
}

class _Draft {
  final term = TextEditingController();
  final definition = TextEditingController();
  final sentence = SentenceEditingController();
  final ipa = TextEditingController();
  final singularPlural = TextEditingController();
  final note = TextEditingController();
  final imageUrl = TextEditingController();
  String? type;
  bool starred = false;
  bool detailsOpen = false;
  bool imageLinkOpen = false;
  bool termInvalid = false;
  bool termDuplicate = false;
  bool definitionInvalid = false;

  void dispose() {
    term.dispose();
    definition.dispose();
    sentence.dispose();
    ipa.dispose();
    singularPlural.dispose();
    note.dispose();
    imageUrl.dispose();
  }
}

const _builtinTypes = <String>{'chunking', 'noun', 'verb', 'adj'};

class _WordEditorState extends State<WordEditor> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _drafts = <_Draft>[_Draft()];
  final _customTypes = <String>[];
  bool _titleInvalid = false;
  bool _saving = false;
  VocabularySet? _existingTarget;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSet;
    if (initial == null) {
      return;
    }
    _title.text = initial.title;
    _description.text = initial.description;
    for (final draft in _drafts) {
      draft.dispose();
    }
    _drafts.clear();
    if (initial.words.isNotEmpty) {
      _drafts.addAll(initial.words.map(_draftFromWord));
      for (final word in initial.words) {
        _rememberType(word.type);
      }
    }
    final focus = widget.focusWordIndex;
    if (focus != null && focus >= 0 && focus < _drafts.length) {
      _drafts[focus].detailsOpen = true;
      return;
    }
    _drafts.add(_Draft());
  }

  _Draft _draftFromWord(VocabularyWord word) {
    final draft = _Draft();
    draft.term.text = word.term;
    draft.definition.text = word.definition;
    draft.sentence.load(word.sentence);
    draft.ipa.text = word.ipa;
    draft.singularPlural.text = word.singularPlural;
    draft.note.text = word.note;
    draft.imageUrl.text = word.imageUrl ?? '';
    draft.type = word.type;
    draft.starred = word.starred;
    return draft;
  }

  @override
  void dispose() {
    super.dispose();
    _title.dispose();
    _description.dispose();
    for (final draft in _drafts) {
      draft.dispose();
    }
  }

  void _deleteWord(int index) {
    if (index < 0 || index >= _drafts.length) {
      return;
    }
    setState(() {
      final removed = _drafts.removeAt(index);
      removed.dispose();
      if (_drafts.isEmpty) {
        _drafts.add(_Draft());
      }
    });
  }

  void _addWord() {
    final draft = _drafts.last;
    final termMissing = draft.term.text.trim().isEmpty;
    final definitionMissing = draft.definition.text.trim().isEmpty;
    if (termMissing || definitionMissing) {
      setState(() {
        draft.termInvalid = termMissing;
        draft.definitionInvalid = definitionMissing;
      });
      return;
    }
    if (_termIsDuplicate(draft)) {
      setState(() => draft.termDuplicate = true);
      _showDuplicateTermNotice();
      return;
    }
    setState(() {
      draft.termInvalid = false;
      draft.termDuplicate = false;
      draft.definitionInvalid = false;
      _drafts.add(_Draft());
    });
  }

  String _termKey(String term) => term.trim().toLowerCase();

  bool _termIsDuplicate(_Draft draft) {
    final key = _termKey(draft.term.text);
    if (key.isEmpty) {
      return false;
    }
    for (final other in _drafts) {
      if (identical(other, draft)) {
        continue;
      }
      if (_termKey(other.term.text) == key) {
        return true;
      }
    }
    if (widget.initialSet != null) {
      return false;
    }
    final target = _targetExistingSet();
    if (target == null) {
      return false;
    }
    return target.words.any((word) => _termKey(word.term) == key);
  }

  bool _markDuplicateTerms() {
    final existing = <String>[
      if (widget.initialSet == null)
        for (final word
            in _targetExistingSet()?.words ?? const <VocabularyWord>[])
          word.term,
    ];
    final counts = <String, int>{};
    void count(String term) {
      final key = _termKey(term);
      if (key.isEmpty) {
        return;
      }
      counts[key] = (counts[key] ?? 0) + 1;
    }

    for (final term in existing) {
      count(term);
    }
    for (final draft in _drafts) {
      count(draft.term.text);
    }
    var found = false;
    for (final draft in _drafts) {
      final duplicate = (counts[_termKey(draft.term.text)] ?? 0) > 1;
      draft.termDuplicate = duplicate;
      if (duplicate) {
        found = true;
      }
    }
    return found;
  }

  void _showDuplicateTermNotice() {
    final localizations = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(localizations.termDuplicate)));
  }

  void _selectType(_Draft draft, String type) {
    setState(() {
      draft.type = draft.type == type ? null : type;
    });
  }

  void _toggleDetails(_Draft draft) {
    setState(() => draft.detailsOpen = !draft.detailsOpen);
  }

  void _toggleImageLink(_Draft draft) {
    setState(() => draft.imageLinkOpen = !draft.imageLinkOpen);
  }

  void _rememberType(String? type) {
    if (type == null || type.isEmpty || _builtinTypes.contains(type)) {
      return;
    }
    if (!_customTypes.contains(type)) {
      _customTypes.add(type);
    }
  }

  String? _builtinFor(String label) {
    final value = label.trim().toLowerCase();
    if (_builtinTypes.contains(value)) {
      return value;
    }
    final localizations = AppLocalizations.of(context);
    if (value == localizations.editorChunking.toLowerCase()) {
      return 'chunking';
    }
    if (value == localizations.editorNoun.toLowerCase()) {
      return 'noun';
    }
    if (value == localizations.editorVerb.toLowerCase()) {
      return 'verb';
    }
    if (value == localizations.editorAdj.toLowerCase()) {
      return 'adj';
    }
    return null;
  }

  Future<void> _promptType(_Draft draft) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _AddTypeDialog(),
    );
    if (!mounted) {
      return;
    }
    final label = name?.trim() ?? '';
    if (label.isEmpty) {
      return;
    }
    final builtin = _builtinFor(label);
    setState(() {
      if (builtin != null) {
        draft.type = builtin;
        return;
      }
      _rememberType(label);
      draft.type = label;
    });
  }

  void _close() {
    if (_saving) {
      return;
    }
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
      return;
    }
    Navigator.of(context).pop();
  }

  void _selectExistingSet(VocabularySet set) {
    setState(() {
      _existingTarget = set;
      _title.text = set.title;
      _description.text = set.description;
      _titleInvalid = false;
    });
  }

  VocabularySet? _targetExistingSet() {
    final title = _title.text.trim();
    final selected = _existingTarget;
    if (selected != null && selected.title.trim() == title) {
      return selected;
    }
    for (final set in widget.existingSets) {
      final id = set.id;
      if (id != null && id.isNotEmpty && set.title.trim() == title) {
        return set;
      }
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final titleMissing = _title.text.trim().isEmpty;
    if (titleMissing) {
      setState(() => _titleInvalid = true);
      return;
    }
    final set = buildVocabularySet(
      title: _title.text,
      description: _description.text,
      cards: <VocabularyCardDraft>[
        for (final draft in _drafts)
          VocabularyCardDraft(
            term: draft.term.text,
            definition: draft.definition.text,
            sentence: draft.sentence.stored,
            ipa: draft.ipa.text,
            singularPlural: draft.singularPlural.text,
            note: draft.note.text,
            type: draft.type,
            imageUrl: draft.imageUrl.text,
            starred: draft.starred,
          ),
      ],
    );
    if (set == null) {
      _close();
      return;
    }
    if (_markDuplicateTerms()) {
      setState(() {});
      _showDuplicateTermNotice();
      return;
    }
    final focus = widget.focusWordIndex;
    final initial = widget.initialSet;
    if (initial != null) {
      final edited = VocabularySet(
        id: initial.id,
        folderId: initial.folderId,
        title: focus != null ? initial.title : set.title,
        description: focus != null ? initial.description : set.description,
        words: set.words,
      );
      setState(() => _saving = true);
      final store = widget.setStore;
      if (store != null) {
        try {
          await store.updateWords(edited);
        } catch (_) {
          if (mounted) {
            setState(() => _saving = false);
          }
          return;
        }
      }
      if (!mounted) {
        return;
      }
      widget.onWordsUpdated?.call(edited);
      setState(() => _saving = false);
      _close();
      return;
    }
    final store = widget.setStore;
    if (store == null) {
      return;
    }
    final target = _targetExistingSet();
    final targetId = target?.id;
    setState(() => _saving = true);
    try {
      if (target != null && targetId != null && targetId.isNotEmpty) {
        final merged = VocabularySet(
          id: targetId,
          folderId: target.folderId,
          title: target.title,
          description: _description.text.trim().isEmpty
              ? target.description
              : _description.text,
          words: <VocabularyWord>[...target.words, ...set.words],
        );
        await store.updateWords(merged);
        if (!mounted) {
          return;
        }
        widget.onWordsUpdated?.call(merged);
      } else {
        await store.save(set);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    _close();
  }

  Widget _draftCard(
    int index, {
    required bool expanded,
    required AppLocalizations localizations,
    Widget? footer,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _WordCard(
        draft: _drafts[index],
        number: index + 1,
        expanded: expanded,
        localizations: localizations,
        customTypes: _customTypes,
        onSelectType: (type) => _selectType(_drafts[index], type),
        onAddType: () => _promptType(_drafts[index]),
        onToggleDetails: () => _toggleDetails(_drafts[index]),
        onToggleImageLink: () => _toggleImageLink(_drafts[index]),
        onChanged: () => setState(() {}),
        onDelete: () => _deleteWord(index),
        footer: footer,
      ),
    );
  }

  Widget _addWordButton(BuildContext context, AppLocalizations localizations) {
    return Align(
      alignment: Alignment.centerRight,
      child: FilledButton.icon(
        key: const Key('word-editor-add-word'),
        onPressed: _addWord,
        style: FilledButton.styleFrom(
          backgroundColor: HomePalette.of(context).newVocab,
          foregroundColor: HomePalette.of(context).onAccent,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const StadiumBorder(),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: Text(localizations.editorAddWord),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final focus = widget.focusWordIndex;
    final editingWord =
        focus != null && focus >= 0 && focus < _drafts.length;
    final addBox = !editingWord;
    final editorIndex = _drafts.length - 1;
    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!editingWord)
          Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: widget.initialSet == null &&
                      widget.existingSets.isNotEmpty
                  ? _ExistingSetMenu(
                      sets: widget.existingSets,
                      onSelected: _selectExistingSet,
                      field: (onOpen) => _SetField(
                        fillKey: const Key('word-editor-title-fill'),
                        fieldKey: const Key('word-editor-title'),
                        label: localizations.editorTitle,
                        controller: _title,
                        hint: localizations.editorTitleHint,
                        errorText: _titleInvalid &&
                                _title.text.trim().isEmpty
                            ? localizations.titleRequired
                            : null,
                        onChanged: _titleInvalid
                            ? (_) => setState(() {})
                            : null,
                        trailing: IconButton(
                          key: const Key('word-editor-title-sets'),
                          onPressed: onOpen,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                          icon: Icon(
                            Icons.expand_more,
                            size: 20,
                            color: HomePalette.of(context).ink,
                          ),
                        ),
                      ),
                    )
                  : _SetField(
                      fillKey: const Key('word-editor-title-fill'),
                      fieldKey: const Key('word-editor-title'),
                      label: localizations.editorTitle,
                      controller: _title,
                      hint: localizations.editorTitleHint,
                      errorText: _titleInvalid && _title.text.trim().isEmpty
                          ? localizations.titleRequired
                          : null,
                      onChanged:
                          _titleInvalid ? (_) => setState(() {}) : null,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SetField(
                fillKey: const Key('word-editor-description-fill'),
                fieldKey: const Key('word-editor-description'),
                controller: _description,
                hint: localizations.editorDescriptionHint,
              ),
            ),
          ],
        ),
        if (!editingWord) const SizedBox(height: 16),
        if (!editingWord)
          Row(
          children: [
            OutlinedButton(
              key: const Key('word-editor-import'),
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: HomePalette.of(context).text,
                side: BorderSide(color: HomePalette.of(context).border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: HomeText.of(context).subtitle
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    localizations.editorImport,
                    style: HomeText.of(context).subtitle
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Spacer(),
            _RoundIconButton(
              buttonKey: const Key('word-editor-search'),
              icon: Icons.search,
            ),
          ],
        ),
        if (!editingWord) const SizedBox(height: 16),
        if (addBox)
          _draftCard(
            editorIndex,
            expanded: true,
            localizations: localizations,
            footer: _addWordButton(context, localizations),
          ),
        if (addBox)
          for (var index = editorIndex - 1; index >= 0; index--)
            _draftCard(
              index,
              expanded: false,
              localizations: localizations,
            ),
        if (!addBox)
          for (var index = 0; index < _drafts.length; index++)
            if (!editingWord || index == focus)
              _draftCard(
                index,
                expanded: editingWord && index == focus,
                localizations: localizations,
              ),
        if (!editingWord && !addBox) ...[
          const SizedBox(height: 4),
          _addWordButton(context, localizations),
        ],
      ],
    );
    final header = _Header(
      localizations: localizations,
      background: widget.onClose == null
          ? HomePalette.of(context).folderFill
          : HomePalette.of(context).page,
      onClose: _close,
      onDone: _save,
      saving: _saving,
    );
    final form = SingleChildScrollView(
      key: const Key('word-editor-scroll'),
      padding: EdgeInsets.fromLTRB(
        widget.onClose == null ? 24 : 0,
        8,
        widget.onClose == null ? 24 : 0,
        32,
      ),
      child: fields,
    );
    if (widget.onClose != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Expanded(child: form),
        ],
      );
    }
    return Scaffold(
      backgroundColor: HomePalette.of(context).folderFill,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              header,
              Expanded(child: form),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.localizations,
    required this.background,
    required this.onClose,
    required this.onDone,
    required this.saving,
  });

  final AppLocalizations localizations;
  final Color background;
  final VoidCallback onClose;
  final VoidCallback onDone;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    final text = HomeText.of(context);
    return ColoredBox(
      color: background,
      child: Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextButton(
            key: const Key('word-editor-back'),
            onPressed: saving ? null : onClose,
            style: TextButton.styleFrom(
              foregroundColor: colors.text,
              padding: const EdgeInsets.fromLTRB(0, 8, 4, 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              alignment: Alignment.center,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.chevron_left, size: 28),
                const SizedBox(width: 2),
                Text(
                  localizations.editorBack,
                  style: text.subtitle.copyWith(height: 1),
                ),
              ],
            ),
          ),
          const Spacer(),
          FilledButton(
            key: const Key('word-editor-done'),
            onPressed: saving ? null : onDone,
            style: FilledButton.styleFrom(
              backgroundColor: colors.newVocab,
              disabledBackgroundColor: colors.newVocab,
              foregroundColor: colors.onAccent,
              disabledForegroundColor: colors.onAccent,
              minimumSize: const Size(0, 44),
              maximumSize: const Size(double.infinity, 44),
              padding: const EdgeInsets.symmetric(horizontal: 23),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              textStyle: text.subtitle.copyWith(color: colors.onAccent),
            ),
            child: saving
                ? SizedBox(
                    key: const Key('word-editor-done-progress'),
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onAccent,
                    ),
                  )
                : Text(localizations.editorDone),
          ),
        ],
      ),
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({
    required this.draft,
    required this.number,
    required this.expanded,
    required this.localizations,
    required this.customTypes,
    required this.onSelectType,
    required this.onAddType,
    required this.onToggleDetails,
    required this.onToggleImageLink,
    required this.onChanged,
    required this.onDelete,
    this.footer,
  });

  final _Draft draft;
  final int number;
  final bool expanded;
  final AppLocalizations localizations;
  final List<String> customTypes;
  final ValueChanged<String> onSelectType;
  final VoidCallback onAddType;
  final VoidCallback onToggleDetails;
  final VoidCallback onToggleImageLink;
  final VoidCallback onChanged;
  final VoidCallback onDelete;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('word-card-$number'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: HomePalette.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HomePalette.of(context).border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A101828),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: expanded ? _expanded(context) : _collapsed(context),
    );
  }

  Widget _toolIcon(
    BuildContext context, {
    required Key buttonKey,
    required IconData icon,
    VoidCallback? onPressed,
  }) {
    return IconButton(
      key: buttonKey,
      onPressed: onPressed ?? () {},
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 22, color: HomePalette.of(context).muted),
    );
  }

  Widget _cardTools(BuildContext context, {VoidCallback? onImage}) {
    return Row(
      children: [
        Text(
          '$number',
          style: HomeText.of(context).heading.copyWith(
            color: HomePalette.of(context).selected,
          ),
        ),
        const Spacer(),
        _toolIcon(
          context,
          buttonKey: Key('word-card-image-$number'),
          icon: Icons.add_photo_alternate_outlined,
          onPressed: onImage,
        ),
        _toolIcon(
          context,
          buttonKey: Key('word-card-edit-$number'),
          icon: Icons.edit_outlined,
        ),
        _toolIcon(
          context,
          buttonKey: Key('word-card-trash-$number'),
          icon: Icons.delete_outline,
          onPressed: onDelete,
        ),
      ],
    );
  }

  Widget _photo(BuildContext context, String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        key: Key('word-card-photo-$number'),
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            key: Key('word-card-photo-$number'),
            width: 72,
            height: 72,
            color: HomePalette.of(context).folderFill,
          );
        },
      ),
    );
  }

  Widget _termLine(BuildContext context) {
    return Text(
      draft.term.text,
      style: HomeText.of(context).subtitle
          .copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget _collapsed(BuildContext context) {
    final image = draft.imageUrl.text.trim();
    final sentence = draft.sentence.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cardTools(context),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: Row(
                  key: Key('word-card-term-column-$number'),
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (image.isNotEmpty) ...[
                      _photo(context, image),
                      const SizedBox(width: 12),
                    ],
                    Flexible(child: _termLine(context)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(width: 1, color: HomePalette.of(context).border),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Align(
                  key: Key('word-card-definition-column-$number'),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    draft.definition.text,
                    style: HomeText.of(context).subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (sentence.isNotEmpty) ...[
          const SizedBox(height: 8),
          FormattedSentence(
            stored: draft.sentence.stored,
            style: HomeText.of(context).body,
          ),
        ],
      ],
    );
  }

  Widget _expanded(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cardTools(context, onImage: onToggleImageLink),
        if (draft.imageLinkOpen) ...[
          const SizedBox(height: 12),
          TextField(
            key: Key('word-image-link-$number'),
            controller: draft.imageUrl,
            onChanged: (_) => onChanged(),
            style: HomeText.of(context).subtitle,
            decoration: InputDecoration(
              hintText: localizations.editorImageLinkHint,
              hintStyle: HomeText.of(context).subtitle
                  .copyWith(color: HomePalette.of(context).placeholder),
              filled: true,
              fillColor: HomePalette.of(context).folderFill,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
        if (draft.imageUrl.text.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: _photo(context, draft.imageUrl.text.trim()),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _LabeledField(
                label: localizations.editorTerm,
                fieldKey: const Key('word-term'),
                controller: draft.term,
                hint: localizations.editorTermHint,
                errorText: draft.termInvalid && draft.term.text.trim().isEmpty
                    ? localizations.termRequired
                    : draft.termDuplicate
                    ? localizations.termDuplicate
                    : null,
                onChanged: draft.termInvalid || draft.termDuplicate
                    ? (_) {
                        draft.termDuplicate = false;
                        onChanged();
                      }
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _LabeledField(
                label: localizations.editorDefinition,
                fieldKey: const Key('word-definition'),
                controller: draft.definition,
                hint: localizations.editorDefinitionHint,
                errorText:
                    draft.definitionInvalid &&
                        draft.definition.text.trim().isEmpty
                    ? localizations.definitionRequired
                    : null,
                onChanged: draft.definitionInvalid
                    ? (_) => onChanged()
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _LabeledField(
          label: localizations.editorSentence,
          fieldKey: const Key('word-sentence'),
          controller: draft.sentence,
          hint: localizations.editorSentenceHint,
          toolbar: SentenceFormatBar(
            controller: draft.sentence,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              localizations.editorDetails,
              style: HomeText.of(context).heading,
            ),
            const Spacer(),
            IconButton(
              key: const Key('word-details-toggle'),
              onPressed: onToggleDetails,
              icon: Icon(
                draft.detailsOpen
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: HomePalette.of(context).text,
              ),
            ),
          ],
        ),
        if (draft.detailsOpen) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _LabeledField(
                  label: localizations.editorIpa,
                  fieldKey: const Key('word-ipa'),
                  controller: draft.ipa,
                  hint: localizations.editorIpaHint,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabeledField(
                  label: localizations.editorSingularPlural,
                  fieldKey: const Key('word-singular-plural'),
                  controller: draft.singularPlural,
                  hint: localizations.editorSingularPluralHint,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabeledField(
                  label: localizations.editorNote,
                  fieldKey: const Key('word-note'),
                  controller: draft.note,
                  hint: localizations.editorNoteHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(
            key: const Key('word-details-divider'),
            height: 1,
            thickness: 1,
            color: HomePalette.of(context).border,
          ),
          const SizedBox(height: 16),
          Text(localizations.editorType, style: HomeText.of(context).subtitle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _TypeChip(
                chipKey: const Key('word-type-chunking'),
                label: localizations.editorChunking,
                tone: _typeTone(context, 'chunking'),
                selected: draft.type == 'chunking',
                onPressed: () => onSelectType('chunking'),
              ),
              _TypeChip(
                chipKey: const Key('word-type-noun'),
                label: localizations.editorNoun,
                tone: _typeTone(context, 'noun'),
                selected: draft.type == 'noun',
                onPressed: () => onSelectType('noun'),
              ),
              _TypeChip(
                chipKey: const Key('word-type-verb'),
                label: localizations.editorVerb,
                tone: _typeTone(context, 'verb'),
                selected: draft.type == 'verb',
                onPressed: () => onSelectType('verb'),
              ),
              _TypeChip(
                chipKey: const Key('word-type-adj'),
                label: localizations.editorAdj,
                tone: _typeTone(context, 'adj'),
                selected: draft.type == 'adj',
                onPressed: () => onSelectType('adj'),
              ),
              for (var index = 0; index < customTypes.length; index++)
                _TypeChip(
                  chipKey: Key('word-type-custom-$index'),
                  label: customTypes[index],
                  tone: _customTone(context),
                  selected: draft.type == customTypes[index],
                  onPressed: () => onSelectType(customTypes[index]),
                ),
              _TypeChip(
                chipKey: const Key('word-editor-type-add'),
                label: '+',
                selected: false,
                onPressed: onAddType,
              ),
            ],
          ),
        ],
        if (footer != null) ...[
          const SizedBox(height: 16),
          footer!,
        ],
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.buttonKey, required this.icon});

  final Key buttonKey;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    return IconButton(
      key: buttonKey,
      onPressed: () {},
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: colors.selectedFill,
        foregroundColor: colors.text,
        fixedSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        shape: const CircleBorder(),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class _ExistingSetMenu extends StatelessWidget {
  const _ExistingSetMenu({
    required this.sets,
    required this.onSelected,
    required this.field,
  });

  final List<VocabularySet> sets;
  final ValueChanged<VocabularySet> onSelected;
  final Widget Function(VoidCallback onOpen) field;

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    final text = HomeText.of(context);
    final localizations = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final menuWidth = constraints.maxWidth;
        return MenuAnchor(
          crossAxisUnconstrained: false,
          alignmentOffset: const Offset(0, 8),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(colors.surface),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            elevation: const WidgetStatePropertyAll(8),
            shadowColor: const WidgetStatePropertyAll(Color(0x33101828)),
            side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            padding:
                const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
            minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
            maximumSize: WidgetStatePropertyAll(Size(menuWidth, double.infinity)),
          ),
          menuChildren: [
            for (var index = 0; index < sets.length; index++) ...[
              if (index > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(height: 1, thickness: 1, color: colors.border),
                ),
              MenuItemButton(
                key: Key('word-editor-existing-set-$index'),
                onPressed: () => onSelected(sets[index]),
                style: MenuItemButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  minimumSize: Size(menuWidth, 0),
                  maximumSize: Size(menuWidth, double.infinity),
                  alignment: Alignment.centerLeft,
                ),
                child: _ExistingSetMenuItem(
                  set: sets[index],
                  titleStyle: text.subtitle.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  metaStyle: text.caption.copyWith(color: colors.muted),
                  termCount:
                      localizations.libraryTermCount(sets[index].words.length),
                ),
              ),
            ],
          ],
          builder: (context, controller, child) {
            return field(() {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            });
          },
        );
      },
    );
  }
}

class _ExistingSetMenuItem extends StatelessWidget {
  const _ExistingSetMenuItem({
    required this.set,
    required this.titleStyle,
    required this.metaStyle,
    required this.termCount,
  });

  final VocabularySet set;
  final TextStyle titleStyle;
  final TextStyle metaStyle;
  final String termCount;

  @override
  Widget build(BuildContext context) {
    final description = set.description.trim();
    final meta = description.isEmpty ? termCount : '$description · $termCount';
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            set.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
          const SizedBox(height: 2),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: metaStyle,
          ),
        ],
      ),
    );
  }
}

class _SetField extends StatelessWidget {
  const _SetField({
    required this.fillKey,
    required this.fieldKey,
    required this.controller,
    required this.hint,
    this.label,
    this.errorText,
    this.onChanged,
    this.trailing,
  });

  final Key fillKey;
  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final String? label;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    final text = HomeText.of(context);
    final lineHeight = (text.body.fontSize ?? 14) * (text.body.height ?? 1);
    final field = ConstrainedBox(
      constraints: BoxConstraints(minHeight: lineHeight),
      child: TextField(
        key: fieldKey,
        controller: controller,
        onChanged: onChanged,
        style: text.body,
        minLines: 1,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        decoration: InputDecoration(
          isCollapsed: true,
          isDense: true,
          hintText: hint,
          hintStyle: text.body.copyWith(color: colors.placeholder),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
    final errorText = this.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: fillKey,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: colors.selectedFill,
            borderRadius: BorderRadius.circular(12),
            border: errorText == null
                ? null
                : Border.all(color: _requiredColor),
          ),
          child: label == null
              ? ConstrainedBox(
                  constraints: BoxConstraints(minHeight: lineHeight * 2),
                  child: Align(alignment: Alignment.centerLeft, child: field),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label!,
                            style: text.body.copyWith(
                              color: colors.selected,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          field,
                        ],
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(errorText, style: text.body.copyWith(color: _requiredColor)),
        ],
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.fieldKey,
    required this.controller,
    required this.hint,
    this.errorText,
    this.onChanged,
    this.toolbar,
  });

  final String label;
  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? toolbar;

  Widget _sentenceField(Widget field) {
    final sentence = controller;
    if (sentence is! SentenceEditingController) {
      return field;
    }
    return CallbackShortcuts(
      bindings: sentenceFormatShortcuts(
        sentence,
        onChanged: onChanged == null ? null : () => onChanged!(sentence.text),
      ),
      child: field,
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: errorText == null
          ? BorderSide.none
          : const BorderSide(color: _requiredColor),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Text(label, style: HomeText.of(context).body)
        else
          const SizedBox(height: 20),
        const SizedBox(height: 6),
        if (toolbar != null) ...[
          toolbar!,
          const SizedBox(height: 6),
        ],
        _sentenceField(
          TextField(
            key: fieldKey,
            controller: controller,
            onChanged: onChanged,
            style: HomeText.of(context).subtitle,
            minLines: 1,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: HomeText.of(context).subtitle
                  .copyWith(color: HomePalette.of(context).placeholder),
              filled: true,
              fillColor: HomePalette.of(context).folderFill,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: HomeText.of(context).body.copyWith(color: _requiredColor),
          ),
        ],
      ],
    );
  }
}

class _TypeTone {
  const _TypeTone({required this.fill, required this.ink});

  final Color fill;
  final Color ink;
}

_TypeTone? _typeTone(BuildContext context, String? type) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (type) {
    'chunking' =>
      dark
          ? const _TypeTone(fill: Color(0xFF3B2764), ink: Color(0xFFD6BBFB))
          : const _TypeTone(fill: Color(0xFFF4EBFF), ink: Color(0xFF6941C6)),
    'noun' =>
      dark
          ? const _TypeTone(fill: Color(0xFF0B3A5B), ink: Color(0xFF7CD4FD))
          : const _TypeTone(fill: Color(0xFFE0F2FE), ink: Color(0xFF026AA2)),
    'verb' =>
      dark
          ? const _TypeTone(fill: Color(0xFF053321), ink: Color(0xFF75E0A7))
          : const _TypeTone(fill: Color(0xFFDCFAE6), ink: Color(0xFF067647)),
    'adj' =>
      dark
          ? const _TypeTone(fill: Color(0xFF4A1224), ink: Color(0xFFFEA3B4))
          : const _TypeTone(fill: Color(0xFFFFE4E8), ink: Color(0xFFC01048)),
    _ => null,
  };
}

_TypeTone _customTone(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return dark
      ? const _TypeTone(fill: Color(0xFF3F2E12), ink: Color(0xFFFEC84B))
      : const _TypeTone(fill: Color(0xFFFEF0C7), ink: Color(0xFFB54708));
}

class _AddTypeDialog extends StatefulWidget {
  const _AddTypeDialog();

  @override
  State<_AddTypeDialog> createState() => _AddTypeDialogState();
}

class _AddTypeDialogState extends State<_AddTypeDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    final text = HomeText.of(context);
    final localizations = AppLocalizations.of(context);
    return Dialog(
      alignment: Alignment.center,
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 400),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(localizations.editorAddType, style: text.heading),
            const SizedBox(height: 16),
            TextField(
              key: const Key('word-editor-type-name'),
              controller: _name,
              autofocus: true,
              style: text.subtitle,
              onSubmitted: (_) => _create(),
              decoration: InputDecoration(
                hintText: localizations.editorTypeNameHint,
                hintStyle: text.subtitle.copyWith(color: colors.placeholder),
                filled: true,
                fillColor: colors.folderFill,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(foregroundColor: colors.text),
                  child: Text(localizations.cancelAction, style: text.subtitle),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('word-editor-type-create'),
                  onPressed: _create,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.newVocab,
                    foregroundColor: colors.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: text.subtitle.copyWith(color: colors.onAccent),
                  ),
                  child: Text(localizations.editorAddType),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.tone,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final _TypeTone? tone;

  @override
  Widget build(BuildContext context) {
    final colors = HomePalette.of(context);
    final tone = this.tone;
    final Color fill;
    final Color ink;
    if (tone != null && selected) {
      final dark = Theme.of(context).brightness == Brightness.dark;
      fill = tone.ink;
      ink = dark ? tone.fill : colors.onAccent;
    } else {
      fill = Colors.transparent;
      ink = colors.placeholder;
    }
    return Material(
      key: chipKey,
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Text(
            label,
            style: HomeText.of(context).body.copyWith(color: ink),
          ),
        ),
      ),
    );
  }
}
