class SentenceBuilderPrompt {
  const SentenceBuilderPrompt({
    required this.wordId,
    required this.word,
    required this.instructions,
  });

  final String wordId;
  final String word;
  final String instructions;
}
