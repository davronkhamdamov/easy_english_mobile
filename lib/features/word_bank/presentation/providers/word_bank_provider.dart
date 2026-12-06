import 'package:flutter/foundation.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../data/repositories/word_bank_repository_impl.dart';
import '../../domain/entities/flashcard_item.dart';
import '../../domain/repositories/word_bank_repository.dart';
import '../../domain/services/spaced_repetition.dart';
import '../state/word_bank_state.dart';

class WordBankProvider extends ChangeNotifier {
  final WordBankRepository _repository;
  bool _disposed = false;
  bool _isFetchingWordBank = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  WordBankState _state = const WordBankState();

  WordBankProvider({WordBankRepository? repository})
    : _repository = repository ?? WordBankRepositoryImpl();

  WordBankState get state => _state;

  Future<void> loadWordBank({bool showLoading = true}) async {
    if (_disposed || _isFetchingWordBank) return;
    _isFetchingWordBank = true;
    _state = _state.copyWith(isLoading: showLoading, clearError: true);
    notifyListeners();

    try {
      final items = await _repository.getWordBankItems();
      if (_disposed) return;
      WordLookupDictionaryService().replaceSavedWords(items);
      List<FlashcardItem> due = [];
      try {
        due = await _repository.getDueFlashcards();
      } catch (_) {
        due = items
            .where(
              (i) =>
                  i.nextReviewAt != null &&
                  !i.nextReviewAt!.isAfter(DateTime.now()),
            )
            .toList();
      }
      _state = _state.copyWith(
        isLoading: false,
        wordItems: items,
        dueFlashcards: due,
      );
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to update your Word Bank. Please try again.',
      );
    } finally {
      _isFetchingWordBank = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _state = _state.copyWith(searchQuery: query);
    notifyListeners();
  }

  void toggleFlip() {
    _state = _state.copyWith(isFlipped: !_state.isFlipped);
    notifyListeners();
  }

  void resetFlip() {
    _state = _state.copyWith(isFlipped: false);
    notifyListeners();
  }

  Future<bool> addWord(FlashcardItem item) async {
    if (_disposed || _state.isSubmitting) return false;
    _state = _state.copyWith(isSubmitting: true, clearError: true);
    notifyListeners();

    try {
      final saved = await _repository.addWord(item);
      if (_disposed) return false;
      WordLookupDictionaryService().registerSavedWord(saved.word, id: saved.id);
      final updatedList =
          _state.wordItems.where((i) => i.id != saved.id).toList()..add(saved);
      _state = _state.copyWith(
        isSubmitting: false,
        wordItems: updatedList,
        dueFlashcards: [
          ..._state.dueFlashcards.where((i) => i.id != saved.id),
          if (saved.nextReviewAt != null &&
              !saved.nextReviewAt!.isAfter(DateTime.now()))
            saved,
        ],
        successMessage: 'Added "${saved.word}" to Word Bank',
      );
      notifyListeners();
      return true;
    } catch (e) {
      _state = _state.copyWith(
        isSubmitting: false,
        errorMessage: 'Unable to update your Word Bank. Please try again.',
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteWord(String id) async {
    if (_disposed || _state.isSubmitting) return false;
    _state = _state.copyWith(isSubmitting: true, clearError: true);
    notifyListeners();

    try {
      final success = await _repository.removeWord(id);
      if (_disposed) return false;
      if (success) {
        for (final item in _state.wordItems.where((item) => item.id == id)) {
          WordLookupDictionaryService().unregisterSavedWord(item.word);
        }
        final updatedList = _state.wordItems
            .where((element) => element.id != id)
            .toList();
        _state = _state.copyWith(
          isSubmitting: false,
          wordItems: updatedList,
          dueFlashcards: _state.dueFlashcards.where((i) => i.id != id).toList(),
          successMessage: 'Word deleted successfully',
        );
      } else {
        _state = _state.copyWith(
          isSubmitting: false,
          errorMessage: 'Unable to delete this word. Please try again.',
        );
      }
      notifyListeners();
      return success;
    } catch (e) {
      _state = _state.copyWith(
        isSubmitting: false,
        errorMessage: 'Unable to update your Word Bank. Please try again.',
      );
      notifyListeners();
      return false;
    }
  }

  Future<void> submitReview(String id, ReviewRating rating) async {
    try {
      final updated = await _repository.submitReview(id: id, rating: rating);
      final updatedList = _state.wordItems.map((item) {
        return item.id == id ? updated : item;
      }).toList();

      _state = _state.copyWith(
        wordItems: updatedList,
        dueFlashcards: _state.dueFlashcards
            .where((item) => item.id != id)
            .toList(),
        isFlipped: false,
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(
        errorMessage: 'Unable to update your Word Bank. Please try again.',
      );
      notifyListeners();
    }
  }
}
