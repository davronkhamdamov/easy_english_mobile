import 'package:flutter/material.dart';
import '../../../grammar/domain/entities/grammar_topic.dart';
import '../../../grammar/presentation/providers/grammar_provider.dart';
import '../../../grammar/presentation/screens/grammar_article_screen.dart';
import '../../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import '../../../grammar/presentation/widgets/grammar_topic_card.dart';

/// Horizontal preview of the grammar roadmap.
class GrammarBannerCarouselWidget extends StatefulWidget {
  final List<GrammarTopic>? topics;
  final GrammarProvider? provider;
  final VoidCallback? onSeeAllTap;
  final double horizontalPadding;

  const GrammarBannerCarouselWidget({
    super.key,
    this.topics,
    this.provider,
    this.onSeeAllTap,
    this.horizontalPadding = 0,
  });

  @override
  State<GrammarBannerCarouselWidget> createState() =>
      _GrammarBannerCarouselWidgetState();
}

class _GrammarBannerCarouselWidgetState
    extends State<GrammarBannerCarouselWidget> {
  late GrammarProvider _provider;
  bool _isLocalProvider = false;

  @override
  void initState() {
    super.initState();
    if (widget.provider != null) {
      _provider = widget.provider!;
    } else {
      _provider = GrammarProvider();
      _isLocalProvider = true;
    }
    _provider.addListener(_onProviderChange);
    if (widget.topics == null && _provider.topics.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _provider.loadRoadmap();
      });
    }
  }

  void _onProviderChange() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant GrammarBannerCarouselWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.provider != null && widget.provider != oldWidget.provider) {
      _provider.removeListener(_onProviderChange);
      if (_isLocalProvider) {
        _provider.dispose();
        _isLocalProvider = false;
      }
      _provider = widget.provider!;
      _provider.addListener(_onProviderChange);
      if (widget.topics == null && _provider.topics.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _provider.loadRoadmap();
        });
      }
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChange);
    if (_isLocalProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  void _openGrammarRoadmap(BuildContext context) {
    if (widget.onSeeAllTap != null) {
      widget.onSeeAllTap!();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GrammarRoadmapScreen(provider: _provider),
        ),
      );
    }
  }

  void _openGrammarArticle(BuildContext context, GrammarTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GrammarArticleScreen(
          topic: topic,
          onLoadTopic: _provider.loadTopicDetails,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final actualTopics = widget.topics ?? _provider.topics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title Header with clickable arrow/button
        InkWell(
          onTap: () => _openGrammarRoadmap(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.horizontalPadding + 4,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Grammars',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        if (actualTopics.isEmpty)
          SizedBox(
            height: 244,
            child: _provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: Text(
                      'No grammar topics available',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth =
                  (constraints.maxWidth - 2 * widget.horizontalPadding)
                      .clamp(0.0, 300.0)
                      .toDouble();
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.horizontalPadding,
                  vertical: 6,
                ),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, topic) in actualTopics.indexed) ...[
                        if (index > 0) const SizedBox(width: 14),
                        SizedBox(
                          width: cardWidth,
                          child: GrammarTopicCard(
                            topic: topic,
                            fillHeight: true,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            onTap: () => _openGrammarArticle(context, topic),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
