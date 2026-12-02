import 'package:flutter/material.dart';
import '../../../auth/data/auth_service.dart';
import '../../../../design_system/design_system.dart';
import '../../../notification/presentation/notifications_screen.dart';
import '../widgets/color_palette_selector_sheet.dart';

/// Full-featured Profile Screen styled with the global monochrome design system.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _deletingAccount = false;

  String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  void _showThemeSelectorModal() {
    final themeController = ThemeController.maybeOf(context);
    final currentMode = themeController?.value ?? ThemeMode.system;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'App Theme',
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose your preferred visual appearance',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            AppSpacing.gapVerticalMd,
            _buildThemeRadioOption(
              ctx,
              title: 'Light Mode',
              subtitle: 'Crisp & vibrant light theme',
              icon: Icons.wb_sunny_outlined,
              mode: ThemeMode.light,
              currentMode: currentMode,
              themeController: themeController,
              isDark: isDark,
            ),
            _buildThemeRadioOption(
              ctx,
              title: 'Dark Mode',
              subtitle: 'Sleek & comfortable dark theme',
              icon: Icons.nightlight_round_outlined,
              mode: ThemeMode.dark,
              currentMode: currentMode,
              themeController: themeController,
              isDark: isDark,
            ),
            _buildThemeRadioOption(
              ctx,
              title: 'System Default',
              subtitle: 'Match system device settings',
              icon: Icons.brightness_auto_outlined,
              mode: ThemeMode.system,
              currentMode: currentMode,
              themeController: themeController,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  void _showColorPaletteSelectorModal() {
    ColorPaletteSelectorSheet.show(context);
  }

  Widget _buildPalettePreviewDots(AppColorPalette palette) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: palette.previewColors.take(3).map((c) {
        return Container(
          margin: const EdgeInsets.only(right: 3),
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.pitchBlack.withValues(alpha: 0.15),
              width: 0.5,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildThemeRadioOption(
    BuildContext bottomSheetContext, {
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
    required ThemeMode currentMode,
    required ThemeController? themeController,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final isSelected = currentMode == mode;
    final activeColor = theme.colorScheme.onSurface;
    final subtextColor = theme.colorScheme.onSurfaceVariant;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.onSurface.withValues(
                  alpha: isDark ? 0.15 : 0.1,
                )
              : theme.colorScheme.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? activeColor : subtextColor,
          size: 22,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? activeColor : theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: subtextColor),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle_rounded, color: activeColor)
          : Icon(
              Icons.radio_button_unchecked,
              color: subtextColor.withValues(alpha: 0.5),
            ),
      onTap: () {
        themeController?.setThemeMode(mode);
        Navigator.pop(bottomSheetContext);
      },
    );
  }

  Future<void> _handleDeleteAccount() async {
    if (_deletingAccount) return;
    setState(() => _deletingAccount = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete account?'),
          content: const Text(
            'This permanently deletes your Easy English account and signs you '
            'out. This action cannot be undone. Your Google account is not deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Delete account'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await _authService.deleteAccount();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (_) {
      if (mounted) {
        DSSnackbar.show(
          context,
          message: 'Unable to delete account. Please try again.',
          variant: DSSnackbarVariant.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  Future<void> _handleSignOut() async {
    if (_deletingAccount) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  void _showSecurityModal() {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final subtextColor = theme.colorScheme.onSurfaceVariant;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Security',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            AppSpacing.gapVerticalMd,
            ListTile(
              leading: Icon(Icons.lock_outline, color: textColor),
              title: Text('Google Account', style: TextStyle(color: textColor)),
              subtitle: Text(
                'Manage your password and two-step verification in your Google Account settings.',
                style: TextStyle(fontSize: 12, color: subtextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutUsDialog() {
    final theme = Theme.of(context);

    showAboutDialog(
      context: context,
      applicationName: 'Easy English IELTS',
      applicationVersion: 'v1.0.0',
      applicationIcon: CircleAvatar(
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        child: Icon(Icons.school, color: theme.colorScheme.onSurface),
      ),
      children: const [
        Text(
          'Easy English is an AI-powered IELTS preparation app offering real-time Speaking evaluation, Essay grading, and personalized study paths.',
        ),
      ],
    );
  }

  void _showHelpCenter() {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final subtextColor = theme.colorScheme.onSurfaceVariant;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help Center & Support',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            AppSpacing.gapVerticalMd,
            ListTile(
              leading: Icon(Icons.email_outlined, color: textColor),
              title: Text(
                'Contact Support',
                style: TextStyle(color: textColor),
              ),
              subtitle: Text(
                'support@easy-english.uz',
                style: TextStyle(fontSize: 12, color: subtextColor),
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.question_answer_outlined,
                color: subtextColor,
              ),
              title: Text('Study tips', style: TextStyle(color: textColor)),
              subtitle: Text(
                'Practice a little every day, review saved words, and use feedback to guide your next session.',
                style: TextStyle(fontSize: 12, color: subtextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final googleUser = _authService.currentUser;
    final displayName = googleUser?.displayName.trim().isNotEmpty == true
        ? googleUser!.displayName
        : 'Your profile';
    final email = googleUser?.email ?? '';
    final photoUrl = googleUser?.photoURL;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.colorScheme.surface;
    final textColor = theme.colorScheme.onSurface;
    final subtextColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. User Header Profile Card (Direct from Google Account)
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.pitchBlack.withValues(
                      alpha: isDark ? 0.2 : 0.04,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Google Avatar Photo
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : null,
                    child: photoUrl == null || photoUrl.isEmpty
                        ? Icon(Icons.person, size: 38, color: textColor)
                        : null,
                  ),
                  const SizedBox(width: 16),

                  // Name and Email from Google Account
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: TextStyle(fontSize: 14, color: subtextColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. Account Section
            _buildSectionHeader('Account', subtextColor),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  _buildProfileTile(
                    icon: Icons.delete_forever_outlined,
                    title: _deletingAccount
                        ? 'Deleting account…'
                        : 'Delete account',
                    onTap: _handleDeleteAccount,
                    titleColor: AppColors.danger,
                    iconColor: AppColors.danger,
                    showArrow: false,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.lock_outline_rounded,
                    title: 'Security',
                    onTap: _showSecurityModal,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. Preferences Section
            _buildSectionHeader('Preferences', subtextColor),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  _buildProfileTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About Us',
                    onTap: _showAboutUsDialog,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.brightness_6_outlined,
                    title: 'Theme',
                    trailingText: _getThemeLabel(
                      ThemeController.maybeOf(context)?.value ??
                          ThemeMode.system,
                    ),
                    onTap: _showThemeSelectorModal,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.palette_outlined,
                    title: 'Color Palette',
                    trailingWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildPalettePreviewDots(
                          ThemeController.maybeOf(context)?.palette ??
                              AppColors.currentPalette,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          (ThemeController.maybeOf(context)?.palette ??
                                  AppColors.currentPalette)
                              .name,
                          style: TextStyle(fontSize: 14, color: subtextColor),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: subtextColor.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                    onTap: _showColorPaletteSelectorModal,
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Support Section
            _buildSectionHeader('Support', subtextColor),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  _buildProfileTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help Center',
                    onTap: _showHelpCenter,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    titleColor: AppColors.danger,
                    iconColor: AppColors.danger,
                    onTap: _handleSignOut,
                    showArrow: false,
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? trailingText,
    Widget? trailingWidget,
    Color? iconColor,
    Color? titleColor,
    bool showArrow = true,
    required ThemeData theme,
  }) {
    final textColor = theme.colorScheme.onSurface;
    final subtextColor = theme.colorScheme.onSurfaceVariant;

    final titleStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: titleColor ?? textColor,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor ?? subtextColor),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: titleStyle)),
            if (trailingText != null) ...[
              Text(
                trailingText,
                style: TextStyle(fontSize: 14, color: subtextColor),
              ),
              const SizedBox(width: 8),
            ],
            ?trailingWidget,
            if (showArrow && trailingWidget == null)
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: subtextColor.withValues(alpha: 0.6),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 52,
      endIndent: 16,
      color: theme.colorScheme.outline.withValues(alpha: 0.2),
    );
  }
}
