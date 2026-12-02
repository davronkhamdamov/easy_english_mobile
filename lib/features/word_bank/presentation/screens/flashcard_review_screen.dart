import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/word_bank_repository_impl.dart';
import '../../domain/entities/flashcard_item.dart';
import '../../domain/repositories/word_bank_repository.dart';
import '../../domain/services/spaced_repetition.dart';
import '../widgets/flashcard_3d_card.dart';
import '../widgets/flashcard_completion_summary.dart';
import '../widgets/flashcard_progress_bar.dart';
import '../widgets/flashcard_rating_buttons.dart';

class FlashcardReviewScreen extends StatefulWidget {
  final List<FlashcardItem>? initialItems;
  final WordBankRepository? repository;
  final String? sessionTitle;

  const FlashcardReviewScreen({
    super.key,
    this.initialItems,
    this.repository,
    this.sessionTitle,
  });

  @override
  State<FlashcardReviewScreen> createState() => _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends State<FlashcardReviewScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final WordBankRepository _repository;
  late SpacedRepetitionSession _session;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isFlipped = false;
  bool _isLoading = false;
  String? _loadError;
  bool _isSubmitting = false;
  ReviewRating? _pendingRating;
  int? _pendingSeconds;
  final Stopwatch _cardStopwatch = Stopwatch();
  bool _isForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cardStopwatch.start();
    _repository = widget.repository ?? WordBankRepositoryImpl();
    _initSession();

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOutBack),
    )..addListener(() => setState(() {}));
  }

  Future<void> _initSession() async {
    _loadError = null;
    if (widget.initialItems != null) {
      _session = SpacedRepetitionSession(
        id: 'session_${DateTime.now().millisecondsSinceEpoch}',
        items: widget.initialItems!,
      );
    } else {
      setState(() => _isLoading = true);
      try {
        final due = await _repository.getDueFlashcards();
        final items = due;
        _session = SpacedRepetitionSession(
          id: 'session_${DateTime.now().millisecondsSinceEpoch}',
          items: items,
        );
      } catch (e) {
        _session = SpacedRepetitionSession(id: 'empty', items: []);
        _loadError = 'Could not load your review cards.';
      } finally {
        _cardStopwatch.reset();
        if (_isForeground) _cardStopwatch.start();
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cardStopwatch.stop();
    _flipController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      _cardStopwatch.start();
    } else {
      _cardStopwatch.stop();
    }
  }

  void _toggleFlip() {
    if (_isLoading || _isSubmitting || _session.isCompleted) return;
    if (_isFlipped) {
      _flipController.reverse().then((_) => setState(() => _isFlipped = false));
    } else {
      _flipController.forward().then((_) => setState(() => _isFlipped = true));
    }
  }

  Future<void> _handleRating(ReviewRating rating) async {
    if (_isSubmitting || _isLoading) return;
    final currentCard = _session.currentCard;
    if (currentCard == null) return;
    final submittedRating = _pendingRating ?? rating;
    _pendingRating = submittedRating;
    _pendingSeconds ??= _cardStopwatch.elapsed.inSeconds.clamp(0, 3600).toInt();
    setState(() => _isSubmitting = true);
    try {
      final saved = await _repository.submitReview(
        id: currentCard.id,
        rating: submittedRating,
        timeSpentSeconds: _pendingSeconds!,
      );
      if (!mounted) return;
      _session.submitRating(submittedRating, savedCard: saved);
      _pendingRating = null;
      _pendingSeconds = null;
      _flipController.reset();
      _cardStopwatch.reset();
      if (_isForeground) _cardStopwatch.start();
      setState(() => _isFlipped = false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your review could not be saved. Check your connection and retry.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _playTts(String text) async {
    try {
      final cleanText = text.trim().replaceAll(RegExp(r'[^\w\s\-]'), '');
      final url =
          'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(cleanText)}&type=1';
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      debugPrint('TTS Error: $e');
    }
  }

  void _restart() {
    if (_isLoading || _isSubmitting || _pendingRating != null) return;
    _cardStopwatch.reset();
    _flipController.reset();
    setState(() {
      _isFlipped = false;
      _session.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.sessionTitle ?? 'Flashcard Review'),
        backgroundColor: AppColors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading || _isSubmitting || _pendingRating != null
                ? null
                : _restart,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_loadError!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _initSession,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _session.totalCards == 0
              ? const Center(child: Text('No cards are due for review.'))
              : _session.isCompleted
              ? FlashcardCompletionSummary(
                  totalCards: _session.totalCards,
                  againCount: _session.againCount,
                  hardCount: _session.hardCount,
                  goodCount: _session.goodCount,
                  easyCount: _session.easyCount,
                  onRestart: _restart,
                  onDone: () => Navigator.of(context).pop(),
                )
              : Column(
                  children: [
                    FlashcardProgressBar(
                      current: _session.cardsReviewed + 1,
                      total: _session.totalCards,
                      progress: _session.progressRatio,
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: _toggleFlip,
                        child: Flashcard3DCard(
                          card: _session.currentCard!,
                          isFlipped: _isFlipped,
                          flipAnimation: _flipAnimation,
                          onPlayWordAudio: () =>
                              _playTts(_session.currentCard!.word),
                          onPlaySentenceAudio: () =>
                              _playTts(_session.currentCard!.example),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_pendingRating != null)
                      FilledButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => _handleRating(_pendingRating!),
                        child: Text(
                          _isSubmitting ? 'Saving…' : 'Retry saving review',
                        ),
                      )
                    else
                      FlashcardRatingButtons(
                        onRatingSelected: _handleRating,
                        card: _session.currentCard,
                        enabled: !_isSubmitting,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
