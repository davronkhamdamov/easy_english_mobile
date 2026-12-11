import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import 'welcome_sample.dart';

enum WelcomeLayout {
  centered('Centered', 'Artwork and copy centered on the screen.'),
  topHero('Top hero', 'Artwork in a wide card with copy below.'),
  split('Split panel', 'Artwork and copy in two distinct sections.'),
  bottomSheet('Bottom sheet', 'A rounded panel holds the copy and action.'),
  framed('Framed card', 'An inset card holds the main content.'),
  fullBleed('Full bleed', 'An edge-to-edge backdrop with copy below.');

  const WelcomeLayout(this.label, this.description);

  final String label;
  final String description;
}

class WelcomeLayoutPreview extends StatelessWidget {
  const WelcomeLayoutPreview({
    super.key,
    required this.layout,
    required this.sample,
    this.thumbnail = false,
  });

  final WelcomeLayout layout;
  final WelcomeSample sample;
  final bool thumbnail;

  static const _phoneWidth = 360.0;
  static const _phoneHeight = 748.0;

  @override
  Widget build(BuildContext context) {
    final phone = AspectRatio(
      aspectRatio: _phoneWidth / _phoneHeight,
      child: FittedBox(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF242824),
            borderRadius: BorderRadius.circular(52),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2B1B2C21),
                blurRadius: 40,
                offset: Offset(0, 22),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(43),
              child: SizedBox(
                width: _phoneWidth - 18,
                height: _phoneHeight - 18,
                child: MediaQuery.withNoTextScaling(
                  child: _WelcomeCanvas(layout: layout, sample: sample),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // The small gallery cards are labeled outside the device frame.
    return thumbnail ? ExcludeSemantics(child: phone) : phone;
  }
}

class _WelcomeCanvas extends StatelessWidget {
  const _WelcomeCanvas({required this.layout, required this.sample});

  final WelcomeLayout layout;
  final WelcomeSample sample;

  static const _paper = Color(0xFFFAFCF8);
  static const _wash = Color(0xFFE5F1DB);
  static const _ink = Color(0xFF1E291E);
  static const _muted = Color(0xFF475747);
  static const _green = Color(0xFF48782B);
  static const _lightGreen = Color(0xFFB8E588);
  static const _dark = Color(0xFF13271B);

  @override
  Widget build(BuildContext context) {
    final composition = switch (layout) {
      WelcomeLayout.centered => (
        artTop: 145.0,
        artHeight: 236.0,
        copyTop: 402.0,
        inset: 28.0,
        actionBottom: 64.0,
        centered: true,
      ),
      WelcomeLayout.topHero => (
        artTop: 94.0,
        artHeight: 268.0,
        copyTop: 397.0,
        inset: 25.0,
        actionBottom: 60.0,
        centered: false,
      ),
      WelcomeLayout.split => (
        artTop: 88.0,
        artHeight: 261.0,
        copyTop: 409.0,
        inset: 26.0,
        actionBottom: 58.0,
        centered: false,
      ),
      WelcomeLayout.bottomSheet => (
        artTop: 110.0,
        artHeight: 266.0,
        copyTop: 435.0,
        inset: 26.0,
        actionBottom: 55.0,
        centered: true,
      ),
      WelcomeLayout.framed => (
        artTop: 106.0,
        artHeight: 226.0,
        copyTop: 343.0,
        inset: 43.0,
        actionBottom: 92.0,
        centered: true,
      ),
      WelcomeLayout.fullBleed => (
        artTop: 100.0,
        artHeight: 290.0,
        copyTop: 414.0,
        inset: 27.0,
        actionBottom: 58.0,
        centered: false,
      ),
    };
    final dark = layout == WelcomeLayout.fullBleed;
    final foreground = dark ? _paper : _ink;

    return Material(
      color: _paper,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ..._backdrop(),
          Positioned(
            top: composition.artTop,
            height: composition.artHeight,
            left: 24,
            right: 24,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: layout == WelcomeLayout.topHero ? _wash : null,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Lottie.asset(
                  sample.artworkAsset,
                  animate: false,
                  fit: BoxFit.contain,
                  delegates: LottieDelegates(
                    values: [
                      ValueDelegate.color(const [
                        '**',
                        'Outline',
                      ], value: dark ? _paper : _ink),
                      ValueDelegate.strokeColor(const [
                        '**',
                        'Outline',
                      ], value: dark ? _paper : _ink),
                      ValueDelegate.color(const [
                        '**',
                        'Surface',
                      ], value: dark ? _dark : _paper),
                      ValueDelegate.color(const [
                        '**',
                        'Accent',
                      ], value: dark ? _lightGreen : _green),
                      ValueDelegate.strokeColor(const [
                        '**',
                        'Accent',
                      ], value: dark ? _lightGreen : _green),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: composition.copyTop,
            left: composition.inset,
            right: composition.inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    sample.title,
                    textAlign: composition.centered
                        ? TextAlign.center
                        : TextAlign.left,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      height: 1.03,
                      letterSpacing: -1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  sample.subtitle,
                  textAlign: composition.centered
                      ? TextAlign.center
                      : TextAlign.left,
                  style: TextStyle(
                    color: dark ? const Color(0xFFDCEAD8) : _muted,
                    fontSize: 21,
                    height: 1.23,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: composition.inset,
            right: composition.inset,
            bottom: composition.actionBottom,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: dark ? _lightGreen : _ink,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  WelcomeSample.signInLabel,
                  style: TextStyle(
                    color: dark ? _dark : _paper,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 125,
            right: 125,
            height: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: dark ? const Color(0xFFA3B8A2) : const Color(0xFFD2DAD0),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _backdrop() => switch (layout) {
    WelcomeLayout.centered || WelcomeLayout.topHero => const [],
    WelcomeLayout.split => const [
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 371,
        child: ColoredBox(color: _wash),
      ),
    ],
    WelcomeLayout.bottomSheet => const [
      ColoredBox(color: _wash),
      Positioned(
        left: 0,
        right: 0,
        top: 396,
        bottom: 0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          ),
        ),
      ),
    ],
    WelcomeLayout.framed => const [
      ColoredBox(color: _wash),
      Positioned(
        left: 24,
        right: 24,
        top: 82,
        bottom: 64,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _paper,
            borderRadius: BorderRadius.all(Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Color(0x181E291E),
                blurRadius: 18,
                offset: Offset(0, 9),
              ),
            ],
          ),
        ),
      ),
    ],
    WelcomeLayout.fullBleed => const [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.40),
            radius: .87,
            colors: [Color(0xFF345D37), _dark],
          ),
        ),
      ),
    ],
  };
}
