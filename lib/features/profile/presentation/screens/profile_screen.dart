import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../../design_system/design_system.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../widgets/color_palette_selector_sheet.dart';
import '../widgets/chatgpt_link_dialog.dart';
import 'edit_profile_screen.dart';
import 'feedback_screen.dart';

/// Full-featured Profile Screen styled with the global monochrome design system.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.chatGptLinked, this.repository});

  final bool? chatGptLinked;
  final ProfileRepository? repository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _deletingAccount = false;

  Future<void> _editProfile(UserEntity user) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          user: user,
          repository: widget.repository ?? ProfileRepositoryImpl(),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    DSSnackbar.show(
      context,
      message: 'Profile saved.',
      variant: DSSnackbarVariant.success,
    );
  }

  Future<void> _openFeedback() async {
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FeedbackScreen(
          repository: widget.repository ?? ProfileRepositoryImpl(),
        ),
      ),
    );
    if (sent != true || !mounted) return;
    DSSnackbar.show(
      context,
      message: 'Feedback sent. Thank you!',
      variant: DSSnackbarVariant.success,
    );
  }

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
            'out. This action cannot be undone.',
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
    } catch (error) {
      debugPrint('[Account deletion] Failed: ${error.runtimeType}.');
      if (mounted) {
        DSSnackbar.show(
          context,
          message: 'Unable to delete account. Please try again.',
          variant: DSSnackbarVariant.danger,
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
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

  Future<void> _openPrivacyPolicy() async {
    const url = String.fromEnvironment(
      'PRIVACY_POLICY_URL',
      defaultValue: 'https://easy-english.uz/policy',
    );
    final uri = Uri.tryParse(url);
    if (uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }
    if (mounted) {
      DSSnackbar.show(
        context,
        message: 'Privacy policy is unavailable.',
        variant: DSSnackbarVariant.danger,
      );
    }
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;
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
            ValueListenableBuilder<UserEntity?>(
              valueListenable: _authService.userChanges,
              builder: (context, user, _) => _buildProfileHeader(theme, user),
            ),
            const SizedBox(height: 24),

            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Link ChatGPT'),
                subtitle: Text(
                  widget.chatGptLinked == true
                      ? 'Connected. Tap to approve a new code.'
                      : 'Approve the code shown in ChatGPT.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => const ChatGptLinkDialog(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Preferences Section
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

            // 3. Support Section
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
                    icon: Icons.feedback_outlined,
                    title: 'Send feedback',
                    onTap: _openFeedback,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: _openPrivacyPolicy,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildProfileTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About Us',
                    onTap: _showAboutUsDialog,
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Account Section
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
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    titleColor: AppColors.danger,
                    iconColor: AppColors.danger,
                    onTap: _handleSignOut,
                    showArrow: false,
                    theme: theme,
                  ),
                  _buildDivider(theme),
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
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ThemeData theme, UserEntity? user) {
    final displayName = user?.displayName.trim() ?? '';
    final photoUrl = user?.photoURL;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pitchBlack.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.2 : 0.04,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
            child: hasPhoto
                ? null
                : Icon(
                    Icons.person,
                    size: 38,
                    color: theme.colorScheme.onSurface,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName.isEmpty ? 'Your profile' : displayName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (user != null && user.email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit profile',
              onPressed: () => _editProfile(user),
            ),
        ],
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
