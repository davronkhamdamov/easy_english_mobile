import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/card/ds_card.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../../../design_system/pages/rich_markdown_page.dart';
import '../../../grammar/presentation/screens/grammar_article_screen.dart';

mixin RichMarkdownDemo<T extends StatefulWidget> on State<T> {
  static const List<Map<String, String>> _markdownLabSamples = [
    {
      'title': 'IELTS Band 8.5 Analysis',
      'tag': 'Academic Rubric',
      'content': '''# 🌟 IELTS Academic Essay Evaluation

The debate over **technological automation** in pedagogical environments continues to provoke divergent viewpoints. While artificial intelligence offers ==customized learning pathways==, human educators remain indispensable for nurturing critical discernment.

> [!TIP] IELTS Examiner Band 8.5 Tip
> Sustained topic development combined with sophisticated lexical collocation (*e.g.*, *pedagogical environments*, *nurturing discernment*) elevates Lexical Resource to Band 9.0.

---

### Evaluation Criteria Matrix
| Assessment Area | Band | Status | Evidence |
| :--- | :--- | :--- | :--- |
| **Task Response** | **8.5** | [badge:success:Mastered] | Clear position throughout |
| **Coherence & Flow** | **9.0** | [badge:primary:Flawless] | Logical paragraph cohesion |
| **Lexical Variety** | **8.5** | [badge:success:Advanced] | High lexical density |
| **Grammar Variety** | **8.5** | [badge:success:Passed] | Diverse subordinate clauses |

---

### Student Action Items:
- [x] Complete timed IELTS Task 2 practice essay
- [x] Review Academic Word List collocations for Task 1
- [ ] Record speaking responses on educational paradigms
- [ ] Practice 3 listening sections with speed 1.25x

```dart
// Band Score Calculator logic
double computeOverallBand(List<double> scores) {
  final avg = scores.reduce((a, b) => a + b) / scores.length;
  // Round up to nearest half-band
  return (avg * 2).round() / 2.0;
}
```
''',
    },
    {
      'title': 'Grammar Diagnostics & Rules',
      'tag': 'Syntax Linter',
      'content': '''# 🔍 Grammar Diagnostics: Prepositional Collocations

A systematic breakdown of frequent grammatical errors in IELTS academic writing.

> [!NOTE] Fundamental Rule
> The preposition `despite` never takes `of`. Always write **despite the evidence** or **in spite of the evidence**.

> [!WARNING] High-Frequency Error
> Avoid: `She is capable to analyze complex data.`
> Correct: `She is capable of analyzing complex data.`

---

### Collocation Reference Table
| Adjective | Governed Preposition | Example Context |
| :--- | :--- | :--- |
| **proficient** | `in` + noun / gerund | *Proficient in academic writing* |
| **detrimental** | `to` + noun | *Detrimental to cognitive agility* |
| **conducive** | `to` + noun | *Conducive to lexical acquisition* |
''',
    },
    {
      'title': 'Complete GFM Spec Showcase',
      'tag': 'All Markdown Elements',
      'content': '''# 🚀 Full Markdown & Rich Extensions

Supports standard CommonMark, GitHub Flavored Markdown (GFM), and custom UI components:

## Inline Formatting
- **Bold text**, *Italic emphasis*, ~~Strikethrough~~, and `inline_code()`.
- Highlights: ==golden highlight== and <mark>mark badge</mark>.
- Math: Einstein's E = mc^2^ and Water H~2~O.

## GitHub Callout Alert Boxes
> [!NOTE]
> General contextual info and informational note.

> [!TIP]
> Helpful examination strategy or pro tip.

> [!IMPORTANT]
> Crucial instructions and exam timing requirements.

> [!WARNING]
> Warnings regarding penalization or common traps.

> [!CAUTION]
> High-risk mistakes to avoid during test conditions.

## Badges & Statuses
[badge:primary:IELTS 8.5] [badge:success:Passed] [badge:warning:In Progress] [badge:danger:Failed]
''',
    },
  ];

  final _markdownInputController = TextEditingController(
    text: _markdownLabSamples.first['content'],
  );
  bool _markdownCustomMode = false;
  int _markdownSampleIndex = 0;
  bool _markdownSelectable = false;
  bool _markdownShowLineNumbers = true;
  bool _markdownWordLookup = true;
  double _markdownFontSize = DSRichMarkdownThemeData.defaultBaseFontSize;

  @override
  void dispose() {
    _markdownInputController.dispose();
    super.dispose();
  }

  Widget buildRichMarkdownDemo(
    bool isDark, {
    required ValueChanged<String> onWordTap,
    required void Function(WordLookupInfo, bool) onWordSaved,
    required ValueChanged<Widget> navigateToScreen,
  }) {
    final currentSample = _markdownLabSamples[_markdownSampleIndex];
    final displayMarkdown = _markdownCustomMode
        ? _markdownInputController.text
        : (currentSample['content'] ?? '');

    final markdownTheme = isDark
        ? DSRichMarkdownThemeData.dark(baseFontSize: _markdownFontSize)
        : DSRichMarkdownThemeData.light(baseFontSize: _markdownFontSize);

    return DSCard(
      variant: DSCardVariant.elevated,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                _markdownCustomMode
                    ? 'Custom Markdown Editor'
                    : currentSample['title']!,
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
              _markdownCustomMode ? 'Live Editor' : currentSample['tag']!,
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
          // Sample switch tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...List.generate(_markdownLabSamples.length, (i) {
                  final isSelected =
                      !_markdownCustomMode && _markdownSampleIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(_markdownLabSamples[i]['title']!),
                      selected: isSelected,
                      selectedColor: AppColors.primaryLight,
                      checkmarkColor: AppColors.primary,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            _markdownCustomMode = false;
                            _markdownSampleIndex = i;
                          });
                        }
                      },
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    avatar: const Icon(Icons.edit_note_rounded, size: 16),
                    label: const Text('Custom Editor'),
                    selected: _markdownCustomMode,
                    selectedColor: AppColors.primaryLight,
                    checkmarkColor: AppColors.primary,
                    onSelected: (val) {
                      if (val) {
                        setState(() => _markdownCustomMode = true);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Custom mode editor field
          if (_markdownCustomMode) ...[
            TextField(
              controller: _markdownInputController,
              maxLines: 5,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
              decoration: InputDecoration(
                hintText:
                    'Type markdown syntax (# Heading, > [!NOTE], ```dart, etc.)...',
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
            const SizedBox(height: 10),

            // Quick Insert Toolbar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMarkdownHelperChip('+ Note Alert', () {
                    _markdownInputController.text +=
                        '\n> [!NOTE]\n> Important note content here.\n';
                    setState(() {});
                  }),
                  _buildMarkdownHelperChip('+ Tip Alert', () {
                    _markdownInputController.text +=
                        '\n> [!TIP]\n> Pro strategy tip for IELTS candidates.\n';
                    setState(() {});
                  }),
                  _buildMarkdownHelperChip('+ Code Block', () {
                    _markdownInputController.text +=
                        '\n```dart\nvoid main() {\n  print("Easy English Mobile");\n}\n```\n';
                    setState(() {});
                  }),
                  _buildMarkdownHelperChip('+ Table', () {
                    _markdownInputController.text +=
                        '\n| Criterion | Score | Status |\n| :--- | :--- | :--- |\n| Lexical Resource | 8.5 | [badge:success:Passed] |\n';
                    setState(() {});
                  }),
                  _buildMarkdownHelperChip('+ Highlight', () {
                    _markdownInputController.text +=
                        ' ==critical lexical item== ';
                    setState(() {});
                  }),
                  _buildMarkdownHelperChip('+ Badge', () {
                    _markdownInputController.text +=
                        ' [badge:primary:Band 8.5] ';
                    setState(() {});
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Rendered Rich Markdown Container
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
            child: DSRichMarkdown(
              displayMarkdown,
              themeData: markdownTheme,
              selectable: _markdownSelectable,
              showLineNumbers: _markdownShowLineNumbers,
              enableInteractiveWordLookup: _markdownWordLookup,
              onWordTap: onWordTap,
              onWordSaved: onWordSaved,
              onTapLink: (text, href, title) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Tapped link: ${href ?? text}'),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Toggles & Settings Bar
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: () =>
                    setState(() => _markdownWordLookup = !_markdownWordLookup),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _markdownWordLookup
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 18,
                      color: _markdownWordLookup
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Word Lookup Popover',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => setState(
                  () => _markdownShowLineNumbers = !_markdownShowLineNumbers,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _markdownShowLineNumbers
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 18,
                      color: _markdownShowLineNumbers
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Code Line Numbers',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () =>
                    setState(() => _markdownSelectable = !_markdownSelectable),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _markdownSelectable
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 18,
                      color: _markdownSelectable
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Selectable Text',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Size:', style: TextStyle(fontSize: 11)),
                  const SizedBox(width: 4),
                  DropdownButton<double>(
                    value: _markdownFontSize,
                    isDense: true,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(
                        value: DSRichMarkdownThemeData.smallBaseFontSize,
                        child: Text('15px', style: TextStyle(fontSize: 12)),
                      ),
                      DropdownMenuItem(
                        value: DSRichMarkdownThemeData.defaultBaseFontSize,
                        child: Text('17px', style: TextStyle(fontSize: 12)),
                      ),
                      DropdownMenuItem(
                        value: DSRichMarkdownThemeData.largeBaseFontSize,
                        child: Text('19px', style: TextStyle(fontSize: 12)),
                      ),
                      DropdownMenuItem(
                        value: DSRichMarkdownThemeData.extraLargeBaseFontSize,
                        child: Text('21px', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _markdownFontSize = val);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Action Launch Full Showcase Button
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              DSButton(
                text: 'Read Full Grammar Article 📖',
                variant: DSButtonVariant.secondary,
                size: DSButtonSize.sm,
                onPressed: () => navigateToScreen(const GrammarArticleScreen()),
              ),
              DSButton(
                text: 'Markdown Playground →',
                variant: DSButtonVariant.ghost,
                size: DSButtonSize.sm,
                onPressed: () => navigateToScreen(const RichMarkdownPage()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMarkdownHelperChip(String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.lightSurfaceVariant,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
