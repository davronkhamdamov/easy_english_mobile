import 'package:flutter/material.dart';
import '../design_system.dart';

class DSLoginPage extends StatelessWidget {
  final ThemeController themeController;
  final VoidCallback onBackToOverview;

  const DSLoginPage({
    super.key,
    required this.themeController,
    required this.onBackToOverview,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: onBackToOverview)),
      body: LoginScreen(
        onGooglePressed: () {
          DSSnackbar.show(
            context,
            message: 'Continue with Google tapped!',
            variant: DSSnackbarVariant.success,
          );
        },
        onApplePressed: () {
          DSSnackbar.show(
            context,
            message: 'Continue with Apple tapped!',
            variant: DSSnackbarVariant.success,
          );
        },
      ),
    );
  }
}
