import 'package:flutter/material.dart';

import '../design_system.dart';
import '../../features/profile/presentation/widgets/color_palette_selector_sheet.dart';

part 'tokens_page_colors.dart';
part 'tokens_page_foundation.dart';

class DSTokensPage extends StatefulWidget {
  final ThemeController themeController;
  final VoidCallback? onBackToOverview;

  const DSTokensPage({
    super.key,
    required this.themeController,
    this.onBackToOverview,
  });

  @override
  State<DSTokensPage> createState() => _DSTokensPageState();
}

class _DSTokensPageState extends State<DSTokensPage> {
  String _sampleTypographyText = 'The quick brown fox jumps over the lazy dog';

  void _updateSampleTypographyText(String value) {
    setState(
      () => _sampleTypographyText = value.isEmpty ? 'Sample Text' : value,
    );
  }

  @override
  Widget build(BuildContext context) => ComponentPageWrapper(
    title: 'Design Tokens',
    subtitle:
        'Color palettes, typography scale, spacing rules, shadows & animation tokens',
    category: 'Foundation',
    themeController: widget.themeController,
    onBackToOverview: widget.onBackToOverview,
    playground: _buildColorPalette(context),
    matrix: _buildTypographyScale(context),
    codeSnippet: _buildSpacingAndRadii(context),
    specs: _buildShadowsAndAnimations(context),
  );
}
