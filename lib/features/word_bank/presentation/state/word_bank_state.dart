import '../../domain/entities/flashcard_item.dart';

class WordBankState {
  final bool isLoading;
  final bool isSubmitting;
  final List<FlashcardItem> wordItems;
  final List<FlashcardItem> dueFlashcards;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final int currentReviewIndex;
  final bool isFlipped;

  const WordBankState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.wordItems = const [],
    this.dueFlashcards = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.currentReviewIndex = 0,
    this.isFlipped = false,
  });

  List<FlashcardItem> get filteredWordItems {
    final query = searchQuery.toLowerCase();
    return wordItems.where((item) {
      return item.word.toLowerCase().contains(query) ||
          item.definition.toLowerCase().contains(query);
    }).toList();
  }

  int get totalWordsCount => wordItems.length;
  int get dueTodayCount => dueFlashcards.length;
  int get masteredCount =>
      wordItems.where((item) => item.masteryLevel >= 4).toList().length;

  WordBankState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<FlashcardItem>? wordItems,
    List<FlashcardItem>? dueFlashcards,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    int? currentReviewIndex,
    bool? isFlipped,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return WordBankState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      wordItems: wordItems ?? this.wordItems,
      dueFlashcards: dueFlashcards ?? this.dueFlashcards,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      currentReviewIndex: currentReviewIndex ?? this.currentReviewIndex,
      isFlipped: isFlipped ?? this.isFlipped,
    );
  }
}
