import 'package:material_ui/material_ui.dart';

import 'welcome_layout.dart';
import 'welcome_sample.dart';

const _previewStage = Color(0xFFF0F4ED);

class WelcomeGallery extends StatefulWidget {
  const WelcomeGallery({super.key});

  @override
  State<WelcomeGallery> createState() => _WelcomeGalleryState();
}

class _WelcomeGalleryState extends State<WelcomeGallery> {
  static const _contentWidth = 1104.0;
  static const _gap = 16.0;

  WelcomeSample _sample = WelcomeSample.aiPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Welcome page variants',
                      style: theme.textTheme.headlineLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Compare six layouts with the same welcome content.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 252,
                    child: DropdownButtonFormField<WelcomeSample>(
                      initialValue: _sample,
                      decoration: const InputDecoration(
                        labelText: 'Welcome content',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      isExpanded: true,
                      items: [
                        for (final sample in WelcomeSample.values)
                          DropdownMenuItem(
                            value: sample,
                            child: Text(sample.label),
                          ),
                      ],
                      onChanged: (sample) {
                        if (sample != null) {
                          setState(() => _sample = sample);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final availableWidth = constraints.maxWidth;
                      final columns = availableWidth >= 880
                          ? 3
                          : (availableWidth >= 520 ? 2 : 1);
                      final tileWidth =
                          (availableWidth - (columns - 1) * _gap) / columns;
                      return Wrap(
                        spacing: _gap,
                        runSpacing: _gap,
                        children: [
                          for (final layout in WelcomeLayout.values)
                            SizedBox(
                              width: tileWidth,
                              child: _LayoutCard(
                                layout: layout,
                                sample: _sample,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({required this.layout, required this.sample});

  final WelcomeLayout layout;
  final WelcomeSample sample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) =>
                _LayoutDetail(initialLayout: layout, sample: sample),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Ink(
              color: _previewStage,
              height: 228,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: WelcomeLayoutPreview(
                    layout: layout,
                    sample: sample,
                    thumbnail: true,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(layout.label, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          layout.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_outward_rounded,
                    color: colors.primary,
                    size: 19,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LayoutDetail extends StatefulWidget {
  const _LayoutDetail({required this.initialLayout, required this.sample});

  final WelcomeLayout initialLayout;
  final WelcomeSample sample;

  @override
  State<_LayoutDetail> createState() => _LayoutDetailState();
}

class _LayoutDetailState extends State<_LayoutDetail> {
  late int _index = widget.initialLayout.index;

  void _showLayout(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final layouts = WelcomeLayout.values;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final layout = layouts[_index];

    return Scaffold(
      backgroundColor: _previewStage,
      appBar: AppBar(
        backgroundColor: colors.surface,
        leading: const BackButton(),
        title: Text(layout.label),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 310),
                    child: WelcomeLayoutPreview(
                      layout: layout,
                      sample: widget.sample,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Material(
                color: colors.surface,
                shape: StadiumBorder(
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Previous layout',
                        onPressed: _index > 0
                            ? () => _showLayout(_index - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Text(
                        '${_index + 1} / ${layouts.length}',
                        semanticsLabel:
                            'Layout ${_index + 1} of ${layouts.length}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      IconButton(
                        tooltip: 'Next layout',
                        onPressed: _index < layouts.length - 1
                            ? () => _showLayout(_index + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
