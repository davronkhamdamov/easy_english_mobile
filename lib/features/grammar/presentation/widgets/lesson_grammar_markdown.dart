import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;

import '../../../../core/theme/app_spacing.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../data/repositories/lesson_grammar_breakdown_repository.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';
import 'grammar_breakdown_preview.dart';
import 'grammar_directive_syntax.dart';

class LessonGrammarMarkdown extends StatefulWidget {
  const LessonGrammarMarkdown(
    this.markdown, {
    super.key,
    this.lessonId,
    this.themeData,
    this.enableWordLookup = false,
    this.showLineNumbers = false,
    this.onTapLink,
    this.onWordSaved,
    this.customBuilders = const {},
    this.repository,
  });

  final String markdown;
  final String? lessonId;
  final DSRichMarkdownThemeData? themeData;
  final bool enableWordLookup;
  final bool showLineNumbers;
  final void Function(String, String?, String)? onTapLink;
  final void Function(WordLookupInfo, bool)? onWordSaved;
  final Map<String, MarkdownElementBuilder> customBuilders;
  final LessonGrammarBreakdownRepository? repository;

  @override
  State<LessonGrammarMarkdown> createState() => _LessonGrammarMarkdownState();
}

class _LessonGrammarMarkdownState extends State<LessonGrammarMarkdown> {
  final _defaultRepository = LessonGrammarBreakdownRepository();
  late Map<int, GrammarDirective> _directives;
  Future<Map<GrammarDirective, LessonGrammarBreakdown>>? _request;

  @override
  void initState() {
    super.initState();
    _prepareMarkdown();
  }

  @override
  void didUpdateWidget(LessonGrammarMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.markdown != oldWidget.markdown ||
        widget.lessonId != oldWidget.lessonId ||
        widget.repository != oldWidget.repository) {
      _prepareMarkdown();
    }
  }

  void _prepareMarkdown() {
    _directives = GrammarDirectiveSyntax.findIn(widget.markdown);
    _request = _directives.isEmpty ? null : _load();
  }

  Future<Map<GrammarDirective, LessonGrammarBreakdown>>? _load() {
    final lessonId = widget.lessonId;
    if (lessonId == null || lessonId.isEmpty) return null;
    return (widget.repository ?? _defaultRepository).loadLesson(lessonId);
  }

  @override
  Widget build(BuildContext context) {
    if (_directives.isEmpty) return _markdown();
    return FutureBuilder<Map<GrammarDirective, LessonGrammarBreakdown>>(
      future: _request,
      builder: (context, snapshot) => _markdown(
        _GrammarDirectiveBuilder((line, id) {
          final directive = _directives[line];
          final snapshotReady =
              snapshot.connectionState == ConnectionState.done;
          final resolved = snapshot.data;
          final breakdown =
              snapshotReady && directive?.id == id && resolved != null
              ? resolved[directive]
              : null;
          if (breakdown != null) {
            return GrammarBreakdownPreview(
              key: ValueKey((line, breakdown.id, breakdown.version)),
              breakdown: breakdown,
            );
          }
          final waiting = snapshot.connectionState == ConnectionState.waiting;
          return _GrammarBlockStatus(
            loading: waiting,
            onRetry: snapshotReady && snapshot.hasError
                ? () {
                    final request = _load();
                    setState(() {
                      _request = request;
                    });
                  }
                : null,
          );
        }),
        ValueKey((widget.lessonId, snapshot)),
      ),
    );
  }

  Widget _markdown([MarkdownElementBuilder? grammarBuilder, Key? key]) =>
      DSRichMarkdown(
        widget.markdown,
        key: key,
        themeData: widget.themeData,
        enableInteractiveWordLookup: widget.enableWordLookup,
        showLineNumbers: widget.showLineNumbers,
        onTapLink: widget.onTapLink,
        onWordSaved: widget.onWordSaved,
        blockSyntaxes: grammarBuilder == null
            ? null
            : [const GrammarDirectiveSyntax()],
        customBuilders: {
          ...widget.customBuilders,
          GrammarDirectiveSyntax.tag: ?grammarBuilder,
        },
      );
}

class _GrammarDirectiveBuilder extends MarkdownElementBuilder {
  _GrammarDirectiveBuilder(this.buildBlock);

  final Widget Function(int line, String id) buildBlock;

  @override
  bool isBlockElement() => true;

  @override
  Widget visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) => SizedBox(
    width: double.infinity,
    child: buildBlock(
      int.parse(element.attributes['line']!),
      element.attributes['id']!,
    ),
  );
}

class _GrammarBlockStatus extends StatelessWidget {
  const _GrammarBlockStatus({required this.loading, this.onRetry});

  final bool loading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(switch ((loading, onRetry != null)) {
              (true, _) => 'Loading grammar breakdown…',
              (_, true) => 'Could not load the grammar breakdown.',
              _ => 'Grammar breakdown unavailable.',
            }),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
