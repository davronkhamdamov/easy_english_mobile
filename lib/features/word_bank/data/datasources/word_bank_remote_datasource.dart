import 'dart:convert';
import 'dart:math';
import '../../../../core/network/api_client.dart';
import 'word_bank_local_datasource.dart';
import '../models/flashcard_item_model.dart';

abstract class WordBankRemoteDataSource {
  Future<List<FlashcardItemModel>> fetchWordBankItems();
  Future<List<FlashcardItemModel>> fetchDueFlashcards();
  Future<FlashcardItemModel> submitReviewRating(
    String id,
    Map<String, dynamic> reviewData,
  );
  Future<FlashcardItemModel> addWord(FlashcardItemModel model);
  Future<bool> deleteWord(String id);
}

class WordBankRemoteDataSourceImpl implements WordBankRemoteDataSource {
  final ApiClient _apiClient;
  final WordBankLocalDataSource? _localDataSource;
  final Map<String, String> _reviewKeys = {};
  final WordBankLocalDataSource Function(String) _cacheFactory;

  WordBankRemoteDataSourceImpl({
    ApiClient? apiClient,
    WordBankLocalDataSource? localDataSource,
    WordBankLocalDataSource Function(String)? cacheFactory,
  }) : _apiClient = apiClient ?? ApiClient(),
       _localDataSource = localDataSource,
       _cacheFactory =
           cacheFactory ?? ((id) => WordBankLocalDataSource(accountId: id));

  Future<WordBankLocalDataSource?> _cache() async {
    if (_localDataSource != null) return _localDataSource;
    final generation = WordBankLocalDataSource.generation;
    try {
      final userId = await _apiClient.getUserId();
      if (userId != null &&
          userId.isNotEmpty &&
          generation == WordBankLocalDataSource.generation) {
        return _cacheFactory('${ApiClient.baseUrl}:$userId');
      }
    } catch (_) {}
    return null;
  }

  Future<List<FlashcardItemModel>> _fetchPages(String path) async {
    final items = <FlashcardItemModel>[];
    final visited = <String>{};
    String? next = path;
    while (next != null) {
      if (!visited.add(next)) throw Exception('Invalid word bank pagination');
      final response = await _apiClient.get(next);
      if (response.statusCode != 200) {
        throw Exception('Could not load word bank (${response.statusCode})');
      }
      final decoded = jsonDecode(response.body);
      final rows = _extractList(decoded, const [
        'results',
        'due_cards',
        'data',
        'items',
        'wordbank',
        'flashcards',
        'words',
      ]);
      items.addAll(
        rows.whereType<Map>().map(
          (row) => FlashcardItemModel.fromJson(Map<String, dynamic>.from(row)),
        ),
      );
      final link = decoded is Map ? decoded['next'] : null;
      if (link is String && link.isNotEmpty) {
        final uri = Uri.parse(link);
        // Pagination may point to the internal Django host behind the gateway.
        next = '${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}';
        if (!next.startsWith('/api/v1/wordbank/')) {
          throw Exception('Invalid word bank pagination path');
        }
      } else {
        next = null;
      }
    }
    return items;
  }

  @override
  Future<List<FlashcardItemModel>> fetchWordBankItems() async {
    final cache = await _cache();
    try {
      final items = await _fetchPages('/api/v1/wordbank/');
      try {
        await cache?.replaceItems(items);
      } catch (_) {}
      return items;
    } catch (_) {
      // Only personal cached data is eligible for offline fallback.
      if (cache != null) {
        try {
          final cached = await cache.getItems();
          if (cached.isNotEmpty ||
              await cache.isFresh(maxAge: const Duration(days: 36500))) {
            return cached;
          }
        } catch (_) {}
      }
      rethrow;
    }
  }

  @override
  Future<List<FlashcardItemModel>> fetchDueFlashcards() async {
    try {
      return await _fetchPages('/api/v1/wordbank/due/');
    } catch (_) {
      final items = await fetchWordBankItems();
      final now = DateTime.now();
      return items
          .where(
            (item) =>
                item.nextReviewAt != null && !item.nextReviewAt!.isAfter(now),
          )
          .toList();
    }
  }

  @override
  Future<FlashcardItemModel> submitReviewRating(
    String id,
    Map<String, dynamic> reviewData,
  ) async {
    final cache = await _cache();
    final fingerprint = '$id:${jsonEncode(reviewData)}';
    final key = _reviewKeys.putIfAbsent(
      fingerprint,
      () => List.generate(
        32,
        (_) => Random.secure().nextInt(16).toRadixString(16),
      ).join(),
    );
    final response = await _apiClient.post(
      '/api/v1/wordbank/$id/review/',
      reviewData,
      idempotencyKey: key,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      final map = _extractMap(decoded, const [
        'data',
        'result',
        'item',
        'flashcard',
      ]);
      final item = FlashcardItemModel.fromJson(map);
      try {
        await cache?.upsertItem(item);
      } catch (_) {}
      _reviewKeys.remove(fingerprint);
      return item;
    }
    throw Exception(
      'Failed to submit review rating (Status: ${response.statusCode})',
    );
  }

  @override
  Future<FlashcardItemModel> addWord(FlashcardItemModel model) async {
    final cache = await _cache();
    final response = await _apiClient.post('/api/v1/wordbank/', model.toJson());
    if (response.statusCode == 201 || response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final map = _extractMap(decoded, const [
        'data',
        'result',
        'item',
        'flashcard',
      ]);
      final item = FlashcardItemModel.fromJson(map);
      try {
        await cache?.upsertItem(item);
      } catch (_) {}
      return item;
    }
    throw Exception('Failed to add word (Status: ${response.statusCode})');
  }

  @override
  Future<bool> deleteWord(String id) async {
    final cache = await _cache();
    final response = await _apiClient.delete('/api/v1/wordbank/$id/');
    if (response.statusCode == 200 || response.statusCode == 204) {
      try {
        await cache?.deleteItem(id);
      } catch (_) {}
      return true;
    }
    throw Exception('Failed to delete word (Status: ${response.statusCode})');
  }

  List<dynamic> _extractList(dynamic decoded, List<String> preferredKeys) {
    if (decoded is List) {
      return decoded;
    }
    if (decoded is Map) {
      for (final key in preferredKeys) {
        if (decoded[key] is List) {
          return decoded[key] as List<dynamic>;
        }
      }
      for (final value in decoded.values) {
        if (value is List) {
          return value;
        }
      }
    }
    return const [];
  }

  Map<String, dynamic> _extractMap(
    dynamic decoded,
    List<String> preferredKeys,
  ) {
    if (decoded is Map) {
      for (final key in preferredKeys) {
        if (decoded[key] is Map) {
          return Map<String, dynamic>.from(decoded[key] as Map);
        }
      }
      return Map<String, dynamic>.from(decoded);
    }
    return const {};
  }
}
