// Copy and artwork from the mobile app's welcome slides.
enum WelcomeSample {
  aiPractice(
    'AI practice',
    'Personalized AI Practice.',
    'Adaptive IELTS exercises tailored to your level.',
    'ai_practice',
  ),
  progress(
    'Progress tracking',
    'Track Your Progress.',
    'See words learned, grammar topics completed, and IELTS bands.',
    'progress',
  ),
  vocabulary(
    'Vocabulary',
    'Build Your Vocabulary.',
    'Save words to your Word Bank and practise them with flashcards.',
    'vocabulary',
  ),
  grammar(
    'Grammar breakdown',
    'Grammar Breakdown',
    'Break down sentences and practise grammar topics you’ve learned.',
    'grammar_breakdown',
  ),
  wordLookups(
    'Word lookups',
    'Word Lookups',
    'Tap unfamiliar words to see their meanings as you read.',
    'word_lookups',
  ),
  listening(
    'YouListen',
    'YouListen',
    'Practise listening with real videos and interactive subtitles.',
    'you_listen',
  );

  const WelcomeSample(this.label, this.title, this.subtitle, this._artwork);

  static const signInLabel = 'Continue with Google';

  final String label;
  final String title;
  final String subtitle;
  final String _artwork;

  String get artworkAsset => 'assets/animations/welcome/$_artwork.json';
}
