import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/card/ds_card.dart';
import '../../../../design_system/components/interactive_text/ds_interactive_text.dart';
import '../../../../design_system/components/interactive_text/ds_word_dropdown.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';

/// Preset reading articles for the Interactive Text Lab.
class PresetReadingSample {
  final String id;
  final String title;
  final String tag;
  final String passage;

  const PresetReadingSample({
    required this.id,
    required this.title,
    required this.tag,
    required this.passage,
  });
}

mixin WordLookupDemo<T extends StatefulWidget> on State<T> {
  static const List<PresetReadingSample> _samples = [
    PresetReadingSample(
      id: 'ielts_reading',
      title: 'IELTS Academic Reading',
      tag: 'Band 8.5 Passage',
      passage:
          'Space exploration pushes the boundaries of human engineering and scientific curiosity. In the modern era, smartphones and satellite communications have become ubiquitous across the globe. Researchers must articulate their findings with meticulous precision to mitigate potential orbital hazards and foster technological innovation.',
    ),
    PresetReadingSample(
      id: 'cognitive_science',
      title: 'Cognitive Neuroscience',
      tag: 'Language Acquisition',
      passage:
          'Regular reading stimulates cognitive resilience and lexical expansion in bilingual learners. To comprehend complex academic literature, students scrutinize grammatical patterns and adopt a pragmatic approach to mastering nuanced collocations.',
    ),
    PresetReadingSample(
      id: 'speaking_cue_card',
      title: 'IELTS Speaking Cue Card',
      tag: 'Model Answer',
      passage:
          'I would like to describe an eloquent mentor whose lucid lectures inspired my passion for global economics. Her profound paradigm shift transformed traditional classroom discourse into a dynamic exploration of real-world problem solving.',
    ),
  ];

  PresetReadingSample _selectedSample = _samples.first;
  final _customTextController = TextEditingController(
    text:
        'Tap any word to see its meaning, hear its pronunciation, and save it for later.',
  );

  bool _isCustomMode = false;
  final DSWordDropdownPlacement _placement = DSWordDropdownPlacement.auto;
  final DSWordHighlightStyle _highlightStyle =
      DSWordHighlightStyle.dottedUnderline;
  double _fontSize = 15.0;
  final TextAlign _textAlign = TextAlign.start;
  final Color _accentColor = AppColors.primary;

  final List<String> _lookupHistory = [];

  @override
  void dispose() {
    _customTextController.dispose();
    super.dispose();
  }

  void recordWordLookup(String word) {
    if (!_lookupHistory.contains(word)) {
      setState(() {
        _lookupHistory.insert(0, word);
        if (_lookupHistory.length > 8) {
          _lookupHistory.removeLast();
        }
      });
    }
  }

  Widget buildWordLookupDemo(
    bool isDark, {
    required void Function(WordLookupInfo, bool) onWordSaved,
  }) {
    final displayText = _isCustomMode
        ? _customTextController.text
        : _selectedSample.passage;

    return DSCard(
      variant: DSCardVariant.elevated,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                _isCustomMode ? 'Your Text' : _selectedSample.title,
                style: AppTypography.label.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _isCustomMode ? 'Reading Practice' : _selectedSample.tag,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mode switch tabs
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Curated Passages')),
                  selected: !_isCustomMode,
                  onSelected: (val) {
                    if (val) setState(() => _isCustomMode = false);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Your Own Text')),
                  selected: _isCustomMode,
                  onSelected: (val) {
                    if (val) setState(() => _isCustomMode = true);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (!_isCustomMode) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _samples.map((sample) {
                  final isSelected = sample.id == _selectedSample.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(sample.title),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) setState(() => _selectedSample = sample);
                      },
                      selectedColor: AppColors.primaryLight,
                      checkmarkColor: AppColors.primary,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            TextField(
              controller: _customTextController,
              maxLines: 2,
              style: TextStyle(
                fontSize: 13.5,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Type or paste English text to explore words...',
                filled: true,
                fillColor: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.lightSurfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
                contentPadding: const EdgeInsets.all(10),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
          ],

          // Interactive Text Area
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: DSInteractiveText(
              displayText,
              textAlign: _textAlign,
              style: TextStyle(
                fontSize: _fontSize,
                height: 1.6,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
              highlightStyle: _highlightStyle,
              activeWordColor: _accentColor,
              dropdownPlacement: _placement,
              onWordTap: recordWordLookup,
              onWordSaved: onWordSaved,
            ),
          ),
          const SizedBox(height: 12),

          // Reading size preference.
          Row(
            children: [
              const Text('Size:', style: TextStyle(fontSize: 11)),
              const SizedBox(width: 4),
              DropdownButton<double>(
                value: _fontSize,
                isDense: true,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(
                    value: 13.0,
                    child: Text('13px', style: TextStyle(fontSize: 12)),
                  ),
                  DropdownMenuItem(
                    value: 15.0,
                    child: Text('15px', style: TextStyle(fontSize: 12)),
                  ),
                  DropdownMenuItem(
                    value: 17.0,
                    child: Text('17px', style: TextStyle(fontSize: 12)),
                  ),
                  DropdownMenuItem(
                    value: 19.0,
                    child: Text('19px', style: TextStyle(fontSize: 12)),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _fontSize = val);
                },
              ),
            ],
          ),

          // Lookup session history chips
          if (_lookupHistory.isNotEmpty) ...[
            const Divider(height: 20),
            Text(
              'Session Lookups:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _lookupHistory.map((w) {
                return InkWell(
                  onTap: () => _showQuickWordDialog(w, onWordSaved),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 11,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          w,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showQuickWordDialog(
    String word,
    void Function(WordLookupInfo, bool) onWordSaved,
  ) async {
    final info = await WordLookupDictionaryService().lookupWord(word);
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: DSWordDropdownCard(
            info: info,
            onClose: () => Navigator.of(ctx).pop(),
            onSaveToggle: (saved) => onWordSaved(info, saved),
          ),
        ),
      ),
    );
  }
}
