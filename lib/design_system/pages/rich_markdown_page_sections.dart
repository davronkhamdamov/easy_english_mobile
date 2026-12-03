part of 'rich_markdown_page.dart';

extension _RichMarkdownPageSections on _RichMarkdownPageState {
  Widget _buildMatrix(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMatrixSection('GitHub Callout Alert Boxes', '''
> [!NOTE]
> **Note Box:** Highlights helpful background context.

> [!TIP]
> **Tip Box:** Advice and pro strategies for high band scores.

> [!IMPORTANT]
> **Important Box:** Essential examination instructions.

> [!WARNING]
> **Warning Box:** Critical errors and penalty warnings.

> [!CAUTION]
> **Caution Box:** High-risk actions to avoid.
'''),
        const SizedBox(height: 16),
        _buildMatrixSection('Interactive Code Blocks with Copy Button', '''
```dart
// Audio speech recognition stream handler
void startRecognition(String targetSentence) {
  _speech.listen(
    onResult: (result) => evaluatePhoneticMatch(result.recognizedWords, targetSentence),
    listenFor: const Duration(seconds: 15),
  );
}
```
'''),
        const SizedBox(height: 16),
        _buildMatrixSection('GFM Data Tables & Checklists', '''
| Band Score | CEFR Level | Criteria Met |
| :--- | :--- | :--- |
| **8.5 - 9.0** | C2 Native Mastery | [badge:success:Flawless] |
| **7.0 - 8.0** | C1 Advanced Command | [badge:primary:Target] |
| **5.5 - 6.5** | B2 Competent | [badge:warning:Review] |

- [x] Master 570 Academic Word List items
- [x] Practice full-length Listening module
- [ ] Record 3 Speaking Part 2 cue cards
'''),
      ],
    );
  }

  Widget _buildMatrixSection(String title, String markdown) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DSCard(
      variant: DSCardVariant.outlined,
      header: Text(
        title,
        style: AppTypography.label.copyWith(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      child: DSRichMarkdown(markdown, showLineNumbers: true),
    );
  }

  Widget _buildCodeSnippet(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DSRichMarkdown('''
### Basic Usage
```dart
import 'package:easy_english/design_system/design_system.dart';

// Render rich markdown
DSRichMarkdown(
  """
  # IELTS Academic Reading
  In modern discourse, **cognitive resilience** is essential.

  > [!TIP] Pro Tip
  > Skim the headings before reading the detailed passage.

  ```dart
  void analyzeScore() => print("Band 8.5");
  ```
  """,
  showLineNumbers: true,
  enableInteractiveWordLookup: true,
  onWordTap: (word) => print("Tapped: \$word"),
)
```

### Full Configuration Props
| Property | Type | Description |
| :--- | :--- | :--- |
| `data` | `String` | Raw Markdown content string |
| `themeData` | `DSRichMarkdownThemeData?` | Custom theme tokens (defaults to theme mode) |
| `selectable` | `bool` | Enables text selection & copy |
| `showLineNumbers` | `bool` | Toggles line numbers in code blocks |
| `enableInteractiveWordLookup` | `bool` | Enables word click dictionary popovers |
| `onTapLink` | `Function(text, href, title)?` | Intercepts link clicks |
| `customBuilders` | `Map<String, MarkdownElementBuilder>?` | Extensible custom HTML/MD builders |
''', showLineNumbers: true),
    ],
  );

  Widget _buildSpecs(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DSRichMarkdown('''
### Specifications & Supported Standards
- **CommonMark Spec:** Full specification compliance for paragraphs, headings H1..H6, emphasis, strong, blockquotes, lists, images, and links.
- **GitHub Flavored Markdown (GFM):** Tables (`| col1 | col2 |`), strikethrough (`~~text~~`), autolinks, and task lists (`- [x]`, `- [ ]`).
- **GitHub Alerts:** `> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`, `> [!INFO]`, `> [!SUCCESS]`, `> [!QUESTION]`.
- **Extended Rich Syntaxes:**
  - Highlights: `==text==` and `<mark>text</mark>`
  - Badges: `[badge:variant:label]`
  - Superscript: `^text^` and Subscript: `~text~`
  - Code Block Mac Toolbar with language tag and clipboard copy button
  - Tap-to-zoom interactive image viewer
  - Live Vocabulary Lookup Integration with CEFR level, phonetic IPA, and audio playback.
'''),
    ],
  );

  Widget _buildToolbarBtn(String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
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
              fontSize: 11.5,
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
