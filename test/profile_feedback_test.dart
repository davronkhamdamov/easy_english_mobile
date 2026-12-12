import 'dart:async';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/design_system/design_system.dart';
import 'package:easy_english/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:easy_english/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:easy_english/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _FeedbackApi extends ApiClient {
  final requests = <({String path, Map<String, dynamic> body, String? key})>[];
  Completer<http.Response> response = Completer<http.Response>();

  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) {
    requests.add((path: path, body: body, key: idempotencyKey));
    return response.future;
  }
}

void main() {
  testWidgets('profile feedback validates, preserves the draft, and retries', (
    tester,
  ) async {
    final api = _FeedbackApi();
    final repository = ProfileRepositoryImpl(
      remoteDatasource: ProfileRemoteDatasource(client: api),
    );
    final theme = AppTheme.darkThemeFor(AppColorPalette.obsidian);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: ProfileScreen(repository: repository),
      ),
    );

    expect(find.text('Notifications'), findsNothing);
    final entry = find.text('Send feedback');
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();

    final sendButton = find.widgetWithText(DSButton, 'Send feedback');
    await tester.ensureVisible(sendButton);
    final buttonFill = tester.widget<AnimatedContainer>(
      find.descendant(of: sendButton, matching: find.byType(AnimatedContainer)),
    );
    final buttonLabel = tester.widget<AnimatedDefaultTextStyle>(
      find.descendant(
        of: sendButton,
        matching: find.byType(AnimatedDefaultTextStyle),
      ),
    );
    expect(
      (buttonFill.decoration! as BoxDecoration).color,
      theme.colorScheme.primary,
    );
    expect(buttonLabel.style.color, theme.colorScheme.onPrimary);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Enter some details.'), findsOneWidget);
    expect(api.requests, isEmpty);

    final category = find.text('General feedback');
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report a problem').last);
    await tester.pumpAndSettle();

    final title = find.byType(TextFormField).first;
    final details = find.byType(TextFormField).last;
    await tester.ensureVisible(title);
    await tester.enterText(title, '  Audio issue  ');
    await tester.ensureVisible(details);
    await tester.enterText(details, '  Playback stops early.  ');
    await tester.ensureVisible(sendButton);
    await tester.tap(sendButton);
    await tester.pump();
    expect(
      find.descendant(
        of: sendButton,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(api.requests, hasLength(1));
    final first = api.requests.single;
    expect(first.path, '/api/v1/feedback/');
    expect(first.body, {
      'category': 'report',
      'title': 'Audio issue',
      'message': 'Playback stops early.',
    });
    expect(first.key, isNotNull);

    api.response.complete(http.Response('{}', 503));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not send your feedback. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('  Audio issue  '), findsOneWidget);
    expect(find.text('  Playback stops early.  '), findsOneWidget);

    api.response = Completer<http.Response>();
    await tester.ensureVisible(sendButton);
    await tester.tap(sendButton);
    await tester.pump();
    expect(api.requests, hasLength(2));
    expect(api.requests.last.key, first.key);
    expect(api.requests.last.body, first.body);
    api.response.complete(http.Response('{}', 200));
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Feedback sent. Thank you!'), findsOneWidget);
  });
}
