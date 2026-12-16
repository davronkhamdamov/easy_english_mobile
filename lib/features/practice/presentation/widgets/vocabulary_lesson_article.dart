import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;

import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../../grammar/presentation/widgets/lesson_grammar_markdown.dart';
import '../../../word_bank/data/repositories/word_bank_repository_impl.dart';
import '../../../word_bank/domain/entities/flashcard_item.dart';
import '../../../word_bank/domain/repositories/word_bank_repository.dart';

class VocabularyLessonArticle extends StatefulWidget {
  const VocabularyLessonArticle({
    super.key,
    required this.markdown,
    this.lessonId,
    required this.cefrLevel,
    required this.theme,
    this.enableWordLookup = false,
    this.onTapLink,
    this.wordBank,
  });

  final String markdown;
  final String? lessonId;
  final String cefrLevel;
  final DSRichMarkdownThemeData theme;
  final bool enableWordLookup;
  final void Function(String text, String? href, String title)? onTapLink;
  final WordBankRepository? wordBank;

  @override
  State<VocabularyLessonArticle> createState() =>
      _VocabularyLessonArticleState();
}

class _VocabularyLessonArticleState extends State<VocabularyLessonArticle> {
  late final _wordBank = widget.wordBank ?? WordBankRepositoryImpl();
  late Map<String, FlashcardItem> _entries;
  final _saved = <String>{};
  final _saving = <String>{};
  final _wordBankRevision = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _entries = _lessonEntries(widget.markdown, widget.cefrLevel);
    if (_entries.isNotEmpty) _loadSavedWords();
  }

  @override
  void didUpdateWidget(VocabularyLessonArticle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.markdown == widget.markdown &&
        oldWidget.cefrLevel == widget.cefrLevel) {
      return;
    }
    final hadEntries = _entries.isNotEmpty;
    _entries = _lessonEntries(widget.markdown, widget.cefrLevel);
    if (!hadEntries && _entries.isNotEmpty) _loadSavedWords();
  }

  @override
  void dispose() {
    _wordBankRevision.dispose();
    super.dispose();
  }

  Future<void> _loadSavedWords() async {
    try {
      final words = await _wordBank.getWordBankItems();
      if (!mounted) return;
      _saved.addAll(words.map((item) => item.word.trim().toLowerCase()));
      _wordBankRevision.value++;
    } catch (_) {
      // Saving can still be attempted when the existing Word Bank is unavailable.
    }
  }

  Future<void> _save(FlashcardItem entry) async {
    final key = entry.word.toLowerCase();
    if (_saved.contains(key) || _saving.contains(key)) return;
    _saving.add(key);
    _wordBankRevision.value++;
    try {
      final saved = await _wordBank.addWord(entry);
      if (!mounted) return;
      WordLookupDictionaryService().registerSavedWord(saved.word, id: saved.id);
      _saved.add(key);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save “${entry.word}”. Try again.')),
      );
    } finally {
      _saving.remove(key);
      if (mounted) _wordBankRevision.value++;
    }
  }

  @override
  Widget build(BuildContext context) => LessonGrammarMarkdown(
    widget.markdown,
    lessonId: widget.lessonId,
    themeData: widget.theme,
    enableWordLookup: widget.enableWordLookup,
    showLineNumbers: true,
    onTapLink: widget.onTapLink,
    onWordSaved: (info, isSaved) {
      final key = info.word.trim().toLowerCase();
      if (isSaved) {
        _saved.add(key);
      } else {
        _saved.remove(key);
      }
      _wordBankRevision.value++;
    },
    customBuilders: {
      'h3': _VocabularyHeadingBuilder((heading) {
        final entry = _entries[heading];
        if (entry == null) return null;
        final key = entry.word.toLowerCase();
        return ListenableBuilder(
          listenable: _wordBankRevision,
          builder: (context, _) {
            final saved = _saved.contains(key);
            return IconButton(
              icon: Icon(saved ? Icons.bookmark : Icons.bookmark_add_outlined),
              tooltip: saved
                  ? 'Saved ${entry.word} to Word Bank'
                  : 'Save ${entry.word} to Word Bank',
              onPressed: saved || _saving.contains(key)
                  ? null
                  : () => _save(entry),
            );
          },
        );
      }),
    },
  );
}

class _VocabularyHeadingBuilder extends MarkdownElementBuilder {
  _VocabularyHeadingBuilder(this.buildSaveButton);

  final Widget? Function(String heading) buildSaveButton;

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final heading = element.textContent.trim();
    final button = buildSaveButton(heading);
    if (button == null) return null;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(heading, style: preferredStyle),
          ),
        ),
        button,
      ],
    );
  }
}

final _phoneticHeading = RegExp(r'^(.+?)\s+(/[^/]+/)$');

Map<String, FlashcardItem> _lessonEntries(String markdown, String level) {
  final blocks = md.Document(
    extensionSet: md.ExtensionSet.gitHubFlavored,
    encodeHtml: false,
  ).parse(markdown);
  final entries = <String, FlashcardItem>{};
  for (var index = 0; index + 1 < blocks.length; index++) {
    final heading = blocks[index];
    final body = blocks[index + 1];
    if (heading is! md.Element || heading.tag != 'h3' || body is! md.Element) {
      continue;
    }
    final meaningBlocks = switch (body.tag) {
      'p' => [body],
      'ul' || 'ol' => (body.children ?? []).whereType<md.Element>(),
      _ => const <md.Element>[],
    };
    final definitions = <String>[];
    final examples = <String>[];
    for (final block in meaningBlocks) {
      final children = block.children ?? const <md.Node>[];
      final paragraph = children.firstOrNull;
      final inline = paragraph is md.Element && paragraph.tag == 'p'
          ? paragraph.children ?? const <md.Node>[]
          : children;
      final last = inline.lastOrNull;
      final example = last is md.Element && last.tag == 'em'
          ? last.textContent.trim()
          : '';
      final definition =
          (example.isEmpty ? inline : inline.take(inline.length - 1))
              .map((node) => node.textContent)
              .join()
              .trim();
      if (definition.isNotEmpty) definitions.add(definition);
      if (example.isNotEmpty) examples.add(example);
    }
    final text = heading.textContent.trim();
    if (text.isEmpty || definitions.isEmpty) continue;
    final phonetic = _phoneticHeading.firstMatch(text);
    entries[text] = FlashcardItem(
      id: '',
      word: phonetic?.group(1) ?? text,
      phonetic: phonetic?.group(2) ?? '',
      cefrLevel: level,
      definition: definitions.join('\n'),
      example: examples.join('\n'),
    );
  }
  return entries;
}
