import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../models/flashcard_item_model.dart';

/// Persistent cache for the downloaded word bank. The normalized word index
/// supports fast exact and prefix lookups without scanning every cached row.
class WordBankLocalDataSource {
  final String accountId;

  WordBankLocalDataSource({required this.accountId});

  String get _databaseName =>
      'word_bank_${base64Url.encode(utf8.encode(accountId))}.db';
  static const _tableName = 'word_bank_items';
  static final Map<String, Future<Database>> _databases = {};
  static int _generation = 0;
  final int _cacheGeneration = _generation;
  static int get generation => _generation;

  Future<Database> get _db async {
    if (_cacheGeneration != _generation) {
      throw StateError('The word bank cache has been cleared.');
    }
    final opening = _databases.putIfAbsent(
      _databaseName,
      () => openDatabase(
        _databaseName,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            normalized_word TEXT NOT NULL,
            payload TEXT NOT NULL
          )
        ''');
          await db.execute(
            'CREATE INDEX word_bank_normalized_word_idx '
            'ON $_tableName(normalized_word)',
          );
          await db.execute('''
          CREATE TABLE word_bank_cache_meta (
            cache_key TEXT PRIMARY KEY,
            fetched_at INTEGER NOT NULL
          )
        ''');
        },
      ),
    );
    try {
      final db = await opening;
      if (_cacheGeneration != _generation) {
        throw StateError('The word bank cache has been cleared.');
      }
      return db;
    } catch (_) {
      if (identical(_databases[_databaseName], opening)) {
        _databases.remove(_databaseName);
      }
      rethrow;
    }
  }

  /// Removes downloaded personal word banks, including caches from older sessions.
  static Future<void> clearCaches() async {
    _generation++;
    final openDatabases = Map.of(_databases);
    _databases.clear();
    final databaseNames = openDatabases.keys.toSet();
    for (final opening in openDatabases.values) {
      try {
        await (await opening).close();
      } catch (_) {
        // Try deleting the database file even if opening or closing failed.
      }
    }

    Object? cleanupError;
    try {
      final directory = Directory(await getDatabasesPath());
      if (await directory.exists()) {
        final pattern = RegExp(r'^word_bank_[A-Za-z0-9_-]+={0,2}\.db$');
        await for (final file in directory.list(followLinks: false)) {
          final name = file.uri.pathSegments.last;
          if (file is File && pattern.hasMatch(name)) databaseNames.add(name);
        }
      }
    } catch (error) {
      cleanupError = error;
    }
    for (final name in databaseNames) {
      try {
        await deleteDatabase(name);
      } catch (error) {
        cleanupError ??= error;
      }
    }
    if (cleanupError != null) throw cleanupError;
  }

  Future<List<FlashcardItemModel>> getItems() async {
    final rows = await (await _db).query(
      _tableName,
      orderBy: 'normalized_word COLLATE NOCASE',
    );
    return rows
        .map(
          (row) => FlashcardItemModel.fromJson(
            // Store canonical API/model JSON in the payload column.
            _decodePayload(row['payload'] as String),
          ),
        )
        .toList();
  }

  Future<List<FlashcardItemModel>> searchByWord(String query) async {
    final normalized = _normalize(query);
    if (normalized.isEmpty) return getItems();
    final rows = await (await _db).query(
      _tableName,
      where: 'normalized_word LIKE ?',
      whereArgs: ['$normalized%'],
      orderBy: 'normalized_word COLLATE NOCASE',
    );
    return rows
        .map(
          (row) => FlashcardItemModel.fromJson(
            Map<String, dynamic>.from(_decodePayload(row['payload'] as String)),
          ),
        )
        .toList();
  }

  Future<void> replaceItems(List<FlashcardItemModel> items) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      batch.delete(_tableName);
      for (final item in items) {
        batch.insert(_tableName, {
          'id': item.id,
          'normalized_word': _normalize(item.word),
          'payload': _encodePayload(item.toJson()),
        });
      }
      batch.insert('word_bank_cache_meta', {
        'cache_key': 'word_bank',
        'fetched_at': DateTime.now().millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await batch.commit(noResult: true);
    });
  }

  Future<void> upsertItem(FlashcardItemModel item) async {
    await (await _db).insert(_tableName, {
      'id': item.id,
      'normalized_word': _normalize(item.word),
      'payload': _encodePayload(item.toJson()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteItem(String id) async {
    await (await _db).delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> isFresh({Duration maxAge = const Duration(hours: 24)}) async {
    final rows = await (await _db).query(
      'word_bank_cache_meta',
      columns: ['fetched_at'],
      where: 'cache_key = ?',
      whereArgs: ['word_bank'],
      limit: 1,
    );
    if (rows.isEmpty) return false;
    final fetchedAt = DateTime.fromMillisecondsSinceEpoch(
      rows.first['fetched_at'] as int,
    );
    return DateTime.now().difference(fetchedAt) < maxAge;
  }

  String _normalize(String value) => value.trim().toLowerCase();

  String _encodePayload(Map<String, dynamic> value) => _jsonEncode(value);
  Map<String, dynamic> _decodePayload(String value) => _jsonDecode(value);
}

String _jsonEncode(Map<String, dynamic> value) => jsonEncode(value);
Map<String, dynamic> _jsonDecode(String value) =>
    Map<String, dynamic>.from(jsonDecode(value) as Map);
