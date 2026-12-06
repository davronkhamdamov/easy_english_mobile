import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/practice_history.dart';

class PracticeHistorySection extends StatefulWidget {
  const PracticeHistorySection({
    super.key,
    required this.loadPage,
    this.showCorrectionIcon = true,
    this.colorSentenceCorrections = false,
    this.showSentencesInline = false,
  });

  final Future<PracticeHistoryPage> Function(int offset) loadPage;
  final bool showCorrectionIcon;
  final bool colorSentenceCorrections;
  final bool showSentencesInline;

  @override
  State<PracticeHistorySection> createState() => _PracticeHistorySectionState();
}

class _PracticeHistorySectionState extends State<PracticeHistorySection>
    with WidgetsBindingObserver {
  final List<PracticeHistoryEntry> _entries = [];
  int _offset = 0;
  int _count = 0;
  int? _progressPercent;
  String? _status;
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load(refresh: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load(refresh: true);
  }

  Future<void> _load({bool refresh = false}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final offset = refresh ? 0 : _offset;
    try {
      final page = await widget.loadPage(offset);
      if (!mounted) return;
      setState(() {
        if (refresh) _entries.clear();
        final ids = _entries.map((entry) => entry.id).toSet();
        _entries.addAll(page.entries.where((entry) => ids.add(entry.id)));
        _offset = offset + page.entries.length;
        _count = page.count;
        _progressPercent = page.progressPercent;
        _status = page.status;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  String _usageDetails(PracticeHistoryUsage usage) => [
    usage.sentence,
    if (usage.correction.isNotEmpty) 'Correction: ${usage.correction}',
    if (usage.explanation.isNotEmpty) usage.explanation,
  ].join('\n\n');

  Widget _coloredUsageDetails(
    BuildContext context,
    PracticeHistoryUsage usage,
  ) {
    final theme = Theme.of(context);
    final correctColor = theme.brightness == Brightness.dark
        ? AppColors.accentGreen
        : AppColors.accentGreenDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          usage.sentence,
          style: TextStyle(
            color: usage.isCorrect ? correctColor : theme.colorScheme.error,
          ),
          semanticsLabel: usage.isCorrect
              ? 'Correct usage. ${usage.sentence}'
              : 'Needs correction. ${usage.sentence}',
        ),
        if (usage.correction.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Correction: ${usage.correction}',
            style: TextStyle(color: correctColor),
          ),
        ],
        if (usage.explanation.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(usage.explanation),
        ],
      ],
    );
  }

  static final _answerLetter = RegExp(r'^[A-Da-d][.)]?$');

  bool _isSentenceUsage(PracticeHistoryUsage usage) =>
      !_answerLetter.hasMatch(usage.sentence.trim());

  @override
  Widget build(BuildContext context) {
    final inline = widget.showSentencesInline;
    final visibleEntries = widget.colorSentenceCorrections
        ? _entries.where(
            (entry) =>
                entry.usages.isEmpty || entry.usages.any(_isSentenceUsage),
          )
        : _entries;
    final progress = _progressPercent == null
        ? null
        : Text(
            '$_progressPercent% · ${_status == 'learned' ? 'Learned' : 'Learning'}',
          );
    final children = <Widget>[
      if (_isLoading) const LinearProgressIndicator(),
      if (_hasError)
        inline
            ? const Text('Could not load saved sentences history.')
            : const ListTile(title: Text('Could not load history.')),
      if (!_isLoading && !_hasError && visibleEntries.isEmpty)
        inline
            ? const Text('No saved sentences history yet.')
            : const ListTile(title: Text('No saved sessions yet.')),
      for (final entry in visibleEntries) ...[
        if (inline)
          for (final usage in entry.usages)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_usageDetails(usage)),
            )
        else if (widget.colorSentenceCorrections)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(entry.savedAt),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                if (entry.usages.isEmpty)
                  const Text('No usage was recorded for this lesson.'),
                for (final (index, usage)
                    in entry.usages.where(_isSentenceUsage).indexed) ...[
                  if (index > 0) const Divider(height: 24),
                  _coloredUsageDetails(context, usage),
                ],
              ],
            ),
          )
        else
          ExpansionTile(
            key: ValueKey(entry.id),
            title: Text(entry.words.join(', ')),
            subtitle: Text(
              MaterialLocalizations.of(context).formatMediumDate(entry.savedAt),
            ),
            children: [
              if (entry.usages.isEmpty)
                ListTile(
                  title: Text(
                    _progressPercent == null
                        ? 'No word usage was recorded.'
                        : 'No usage was recorded for this lesson.',
                  ),
                ),
              for (final usage in entry.usages)
                ListTile(
                  leading: usage.isCorrect
                      ? const Icon(
                          Icons.check_circle_outline,
                          semanticLabel: 'Correct usage',
                        )
                      : widget.showCorrectionIcon
                      ? const Icon(
                          Icons.info_outline,
                          semanticLabel: 'Needs correction',
                        )
                      : null,
                  title: Text(
                    usage.word,
                    semanticsLabel:
                        !usage.isCorrect && !widget.showCorrectionIcon
                        ? '${usage.word}, needs correction'
                        : null,
                  ),
                  subtitle: Text(_usageDetails(usage)),
                ),
            ],
          ),
      ],
      Wrap(
        children: [
          if (!inline || _hasError)
            TextButton(
              onPressed: _isLoading ? null : () => _load(refresh: true),
              child: Text(_hasError ? 'Retry' : 'Refresh history'),
            ),
          if (_offset < _count)
            TextButton(
              onPressed: _isLoading ? null : () => _load(),
              child: const Text('Load more'),
            ),
        ],
      ),
    ];

    if (widget.colorSentenceCorrections) {
      return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        leading: const Icon(Icons.history),
        title: const Text('History'),
        subtitle: progress,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (inline) ...[
          Text(
            'Saved sentences history',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
        ] else
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history),
            title: const Text('History'),
            subtitle: progress,
          ),
        ...children,
      ],
    );
  }
}
