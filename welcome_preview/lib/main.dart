import 'package:material_ui/material_ui.dart';

import 'welcome_gallery.dart';

void main() => runApp(const WelcomePreviewApp());

class WelcomePreviewApp extends StatelessWidget {
  const WelcomePreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1E291E);
    const muted = Color(0xFF4E5D4F);

    return MaterialApp(
      title: 'Easy English Welcome Preview',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF48782B),
          primary: const Color(0xFF48782B),
          surface: const Color(0xFFFAFCF8),
          onSurface: ink,
          onSurfaceVariant: muted,
          outlineVariant: const Color(0xFFDCE5D8),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 38,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.3,
          ),
          titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(fontSize: 14, height: 1.35),
          bodyLarge: TextStyle(fontSize: 16, height: 1.35),
        ).apply(bodyColor: ink, displayColor: ink),
      ),
      home: const WelcomeGallery(),
    );
  }
}
