import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/auth/data/models/auth_session_model.dart';
import 'package:easy_english/features/auth/presentation/screens/telegram_membership_gate.dart';

class _MembershipApi extends ApiClient {
  bool allowed = false;
  int checks = 0;

  @override
  Future<http.Response> get(String path) async {
    checks++;
    expect(path, '/api/v1/telegram-membership/');
    return http.Response(
      jsonEncode({'allowed': allowed, if (!allowed) 'linked': true}),
      200,
    );
  }
}

void main() {
  testWidgets('uses membership returned by sign-in before rechecking', (
    tester,
  ) async {
    final api = _MembershipApi();
    final session = AuthSessionModel.fromJson({
      'telegram_membership': {'allowed': true, 'linked': true},
    });
    await tester.pumpWidget(
      MaterialApp(
        home: TelegramMembershipGate(
          apiClient: api,
          consumeLoginMembership: () => session.telegramMembership,
          child: const Text('Learning dashboard'),
        ),
      ),
    );

    expect(find.text('Learning dashboard'), findsOneWidget);
    expect(api.checks, 0);

    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(api.checks, 1);
    expect(find.text('Open Telegram bot'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('opens learning when the backend disables the gate', (
    tester,
  ) async {
    final api = _MembershipApi()..allowed = true;
    await tester.pumpWidget(
      MaterialApp(
        home: TelegramMembershipGate(
          apiClient: api,
          child: const Text('Learning dashboard'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learning dashboard'), findsOneWidget);
    expect(api.checks, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('requires verified Telegram membership before showing learning', (
    tester,
  ) async {
    final api = _MembershipApi();
    await tester.pumpWidget(
      MaterialApp(
        home: TelegramMembershipGate(
          apiClient: api,
          child: const Text('Learning dashboard'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open Telegram bot'), findsOneWidget);
    expect(find.text('Join @easyenglishapp'), findsNothing);
    expect(find.text('Learning dashboard'), findsNothing);

    await tester.tap(find.text('Verify membership'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Join and verify your subscription in the bot, then try again here.',
      ),
      findsOneWidget,
    );
    expect(find.text('Learning dashboard'), findsNothing);

    api.allowed = true;
    await tester.tap(find.text('Verify membership'));
    await tester.pumpAndSettle();
    expect(find.text('Learning dashboard'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('closes open lessons when a periodic check revokes access', (
    tester,
  ) async {
    final api = _MembershipApi()..allowed = true;
    await tester.pumpWidget(
      MaterialApp(
        home: TelegramMembershipGate(
          apiClient: api,
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const Text('Open lesson')),
              ),
              child: const Text('Start lesson'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start lesson'));
    await tester.pumpAndSettle();
    expect(find.text('Open lesson'), findsOneWidget);

    api.allowed = false;
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.text('Open lesson'), findsNothing);
    expect(find.text('Open Telegram bot'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
