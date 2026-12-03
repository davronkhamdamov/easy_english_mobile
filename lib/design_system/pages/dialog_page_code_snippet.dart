part of 'dialog_page.dart';

extension _DSDialogPageCodeSnippet on _DSDialogPageState {
  // --- 3. CODE SNIPPET ---
  Widget _buildCodeSnippet(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;

    final code =
        '''
DSDialog.show(
  context: context,
  title: '$_title',
  message: '$_message',
  ${_confirmText.isNotEmpty ? "confirmText: '$_confirmText'," : ""}
  ${_cancelText.isNotEmpty ? "cancelText: '$_cancelText'," : ""}
  onConfirm: () {
    // Confirm callback
  },
  onCancel: () {
    // Cancel callback
  },
);
''';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Generated Flutter Code',
              style: AppTypography.h2.copyWith(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            DSButton(
              text: 'Copy Code',
              variant: DSButtonVariant.outline,
              size: DSButtonSize.sm,
              leftIcon: const Icon(Icons.copy_rounded, size: 14),
              onPressed: () {
                DSSnackbar.show(
                  context,
                  message: 'Dialog code copied to clipboard!',
                  variant: DSSnackbarVariant.success,
                );
              },
            ),
          ],
        ),
        AppSpacing.gapVerticalMd,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface
                : AppColors.darkSurfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: SelectableText(
            code,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: AppColors.accentSky,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
