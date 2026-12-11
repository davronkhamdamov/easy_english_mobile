import 'package:flutter/material.dart';

import '../../../../design_system/components/illustration/ds_hero_illustration.dart';

class LoginWelcomeArtwork extends StatelessWidget {
  final PageController controller;
  final List<DSHeroIllustrationVariant> illustrations;
  final int currentIndex;
  final Color accentColor;
  final ValueChanged<int> onPageChanged;

  const LoginWelcomeArtwork({
    super.key,
    required this.controller,
    required this.illustrations,
    required this.currentIndex,
    required this.accentColor,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      physics: const BouncingScrollPhysics(),
      onPageChanged: onPageChanged,
      itemCount: illustrations.length,
      itemBuilder: (context, index) => Center(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SizedBox.square(
            dimension: 280,
            child: DSHeroIllustration(
              variant: illustrations[index],
              accentColor: accentColor,
              active: index == currentIndex,
            ),
          ),
        ),
      ),
    );
  }
}
