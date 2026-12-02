import 'dart:async';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/ai_coach/domain/entities/ai_coach_recommendation.dart';
import 'package:easy_english/features/ai_coach/domain/entities/five_tier_recommendation.dart';
import 'package:easy_english/features/ai_coach/domain/repositories/ai_coach_repository.dart';
import 'package:easy_english/features/ai_coach/domain/usecases/fetch_ai_recommendations_usecase.dart';
import 'package:easy_english/features/ai_coach/presentation/providers/ai_coach_provider.dart';
import 'package:easy_english/features/auth/presentation/screens/login_screen.dart';
import 'package:easy_english/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _DelayedCoachRepository implements AiCoachRepository {
  final result = Completer<AiCoachRecommendation>();
  int calls = 0;

  @override
  Future<AiCoachRecommendation> getRecommendations() {
    calls++;
    return result.future;
  }

  @override
  Future<FiveTierRecommendation> get5TierRecommendations() async =>
      FiveTierRecommendation.empty();
}

class _OfflineApiClient extends ApiClient {
  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    throw StateError('offline');
  }
}

void main() {
  test('streak protection is not reported as saved when offline', () async {
    final source = DashboardRemoteDataSourceImpl(
      apiClient: _OfflineApiClient(),
    );
    expect(await source.activateStreakFreeze(), isFalse);
  });

  test(
    'coach completion after leaving screen does not notify disposed provider',
    () async {
      final repository = _DelayedCoachRepository();
      final provider = AiCoachProvider(
        fetchAiRecommendationsUseCase: FetchAiRecommendationsUseCase(
          repository,
        ),
      );
      final pending = provider.fetchRecommendations();
      await provider.fetchRecommendations();
      expect(repository.calls, 1);
      provider.dispose();
      repository.result.completeError(
        StateError('private implementation detail'),
      );
      await pending;
      expect(
        provider.errorMessage,
        isNot(contains('private implementation detail')),
      );
    },
  );

  testWidgets('Apple sign-in is only offered with a working callback', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.text('Continue with Apple'), findsNothing);
    var called = false;
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(onApplePressed: () => called = true)),
    );
    await tester.ensureVisible(find.text('Continue with Apple'));
    await tester.tap(find.text('Continue with Apple'));
    expect(called, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
