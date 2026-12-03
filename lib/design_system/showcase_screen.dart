import 'package:flutter/material.dart';

import 'design_system.dart';

enum ShowcasePage {
  overview,
  login,
  button,
  input,
  card,
  badge,
  snackbar,
  dialog,
  tokens,
  interactiveText,
  richMarkdown,
}

class DSShowcaseScreen extends StatefulWidget {
  final ThemeController themeController;
  const DSShowcaseScreen({super.key, required this.themeController});
  @override
  State<DSShowcaseScreen> createState() => _DSShowcaseScreenState();
}

class _DSShowcaseScreenState extends State<DSShowcaseScreen> {
  ShowcasePage _activePage = ShowcasePage.overview;
  @override
  Widget build(BuildContext context) => switch (_activePage) {
    ShowcasePage.overview => _ShowcaseOverview(
      themeController: widget.themeController,
      onSelectPage: (page) => setState(() => _activePage = page),
    ),
    ShowcasePage.login => DSLoginPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.button => DSButtonPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.input => DSInputPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.card => DSCardPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.badge => DSBadgePage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.snackbar => DSSnackbarPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.dialog => DSDialogPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.tokens => DSTokensPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.interactiveText => DSInteractiveTextPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
    ShowcasePage.richMarkdown => RichMarkdownPage(
      themeController: widget.themeController,
      onBackToOverview: _showOverview,
    ),
  };
  void _showOverview() => setState(() => _activePage = ShowcasePage.overview);
}

class _ShowcaseOverview extends StatefulWidget {
  final ThemeController themeController;
  final ValueChanged<ShowcasePage> onSelectPage;
  const _ShowcaseOverview({
    required this.themeController,
    required this.onSelectPage,
  });
  @override
  State<_ShowcaseOverview> createState() => _ShowcaseOverviewState();
}

class _ShowcaseOverviewState extends State<_ShowcaseOverview> {
  bool _isLoading = false;
  bool _isDisabled = false;
  bool _showsError = false;
  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final foreground = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          'Design System Spec',
          style: AppTypography.h2.copyWith(color: foreground),
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle Light/Dark Theme',
            onPressed: widget.themeController.toggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _StateControls(
            isLoading: _isLoading,
            isDisabled: _isDisabled,
            showsError: _showsError,
            onLoadingChanged: (value) => setState(() => _isLoading = value),
            onDisabledChanged: (value) => setState(() => _isDisabled = value),
            onErrorChanged: (value) => setState(() => _showsError = value),
          ),
          AppSpacing.gapVerticalLg,
          Text(
            'Explore components',
            style: AppTypography.h2.copyWith(color: foreground),
          ),
          AppSpacing.gapVerticalMd,
          _ComponentGrid(onSelectPage: widget.onSelectPage),
          AppSpacing.gapVerticalLg,
          Text(
            'Live component preview',
            style: AppTypography.h2.copyWith(color: foreground),
          ),
          AppSpacing.gapVerticalMd,
          _ComponentPreview(
            isLoading: _isLoading,
            isDisabled: _isDisabled,
            showsError: _showsError,
          ),
        ],
      ),
    );
  }
}

class _StateControls extends StatelessWidget {
  final bool isLoading;
  final bool isDisabled;
  final bool showsError;
  final ValueChanged<bool> onLoadingChanged;
  final ValueChanged<bool> onDisabledChanged;
  final ValueChanged<bool> onErrorChanged;
  const _StateControls({
    required this.isLoading,
    required this.isDisabled,
    required this.showsError,
    required this.onLoadingChanged,
    required this.onDisabledChanged,
    required this.onErrorChanged,
  });
  @override
  Widget build(BuildContext context) => DSCard(
    variant: DSCardVariant.outlined,
    child: Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        FilterChip(
          label: const Text('Loading'),
          selected: isLoading,
          onSelected: onLoadingChanged,
        ),
        FilterChip(
          label: const Text('Disabled'),
          selected: isDisabled,
          onSelected: onDisabledChanged,
        ),
        FilterChip(
          label: const Text('Validation error'),
          selected: showsError,
          onSelected: onErrorChanged,
        ),
      ],
    ),
  );
}

class _ComponentGrid extends StatelessWidget {
  final ValueChanged<ShowcasePage> onSelectPage;
  const _ComponentGrid({required this.onSelectPage});
  static const _items = <({ShowcasePage page, String title, IconData icon})>[
    (
      page: ShowcasePage.login,
      title: 'Login Screen',
      icon: Icons.lock_open_rounded,
    ),
    (
      page: ShowcasePage.button,
      title: 'DSButton',
      icon: Icons.smart_button_rounded,
    ),
    (page: ShowcasePage.input, title: 'DSInput', icon: Icons.input_rounded),
    (
      page: ShowcasePage.card,
      title: 'DSCard',
      icon: Icons.crop_portrait_rounded,
    ),
    (page: ShowcasePage.badge, title: 'DSBadge', icon: Icons.stars_rounded),
    (
      page: ShowcasePage.snackbar,
      title: 'DSSnackbar',
      icon: Icons.notifications_active_rounded,
    ),
    (
      page: ShowcasePage.dialog,
      title: 'DSDialog',
      icon: Icons.open_in_new_rounded,
    ),
    (
      page: ShowcasePage.tokens,
      title: 'Design Tokens',
      icon: Icons.token_rounded,
    ),
    (
      page: ShowcasePage.interactiveText,
      title: 'Interactive Text',
      icon: Icons.text_snippet_rounded,
    ),
    (
      page: ShowcasePage.richMarkdown,
      title: 'Rich Markdown',
      icon: Icons.description_rounded,
    ),
  ];
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.md,
    children: _items
        .map(
          (item) => SizedBox(
            width: 180,
            child: DSButton(
              text: item.title,
              variant: DSButtonVariant.outline,
              leftIcon: Icon(item.icon),
              onPressed: () => onSelectPage(item.page),
            ),
          ),
        )
        .toList(),
  );
}

class _ComponentPreview extends StatelessWidget {
  final bool isLoading;
  final bool isDisabled;
  final bool showsError;
  const _ComponentPreview({
    required this.isLoading,
    required this.isDisabled,
    required this.showsError,
  });
  @override
  Widget build(BuildContext context) => DSCard(
    variant: DSCardVariant.elevated,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            DSButton(
              text: 'Primary',
              isLoading: isLoading,
              disabled: isDisabled,
              onPressed: () {},
            ),
            DSButton(
              text: 'Secondary',
              variant: DSButtonVariant.secondary,
              disabled: isDisabled,
              onPressed: () {},
            ),
            const DSBadge(
              label: 'Active',
              variant: DSBadgeVariant.success,
              icon: Icon(Icons.check_circle),
            ),
            const DSBadge(label: 'Pending', variant: DSBadgeVariant.warning),
          ],
        ),
        AppSpacing.gapVerticalLg,
        DSInput(
          label: 'Preview input',
          placeholder: 'Enter a value',
          disabled: isDisabled,
          errorText: showsError ? 'Validation message' : null,
        ),
      ],
    ),
  );
}
