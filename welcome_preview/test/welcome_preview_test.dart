import 'package:easy_english_welcome_preview/main.dart';
import 'package:easy_english_welcome_preview/welcome_layout.dart';
import 'package:easy_english_welcome_preview/welcome_sample.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the gallery shows all six layouts at desktop width', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WelcomePreviewApp());

    expect(find.byType(WelcomeLayoutPreview), findsNWidgets(6));
    expect(find.text('Easy English'), findsNothing);
    for (final layout in WelcomeLayout.values) {
      expect(find.text(layout.label).hitTestable(), findsOneWidget);
    }
  });

  testWidgets('changing the welcome content updates every layout', (
    tester,
  ) async {
    await tester.pumpWidget(const WelcomePreviewApp());

    final previews = find.byType(WelcomeLayoutPreview);
    expect(
      tester
          .widgetList<WelcomeLayoutPreview>(previews)
          .map((preview) => preview.sample),
      everyElement(WelcomeSample.aiPractice),
    );

    await tester.tap(find.text('AI practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vocabulary'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<WelcomeLayoutPreview>(previews)
          .map((preview) => preview.sample),
      everyElement(WelcomeSample.vocabulary),
    );

    await tester.tap(find.text(WelcomeLayout.centered.label));
    await tester.pumpAndSettle();

    expect(find.text(WelcomeSample.vocabulary.title), findsOneWidget);
    expect(find.text(WelcomeSample.vocabulary.subtitle), findsOneWidget);
    expect(find.text(WelcomeSample.signInLabel), findsOneWidget);

    await tester.tap(find.byTooltip('Next layout'));
    await tester.pumpAndSettle();
    expect(find.text(WelcomeSample.vocabulary.title), findsOneWidget);
  });

  testWidgets(
    'a phone can open and browse layouts, then return to the gallery',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const WelcomePreviewApp());

      final lastLayout = find.text(WelcomeLayout.fullBleed.label);
      await tester.ensureVisible(lastLayout);
      await tester.tap(lastLayout);
      await tester.pumpAndSettle();

      expect(find.text('6 / 6'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.chevron_right_rounded),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Previous layout'));
      await tester.pumpAndSettle();

      expect(find.text('Framed card'), findsOneWidget);
      expect(find.text('5 / 6'), findsOneWidget);

      await tester.tap(find.byTooltip('Next layout'));
      await tester.pumpAndSettle();

      expect(find.text('Full bleed'), findsOneWidget);
      expect(find.text('6 / 6'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Welcome page variants'), findsOneWidget);
      expect(lastLayout.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
