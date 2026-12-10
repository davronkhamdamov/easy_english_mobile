import 'package:flutter/material.dart';
import '../../data/repositories/youtube_listening_repository.dart';
import '../widgets/youtube_search_tab.dart';

class YoutubeListeningScreen extends StatefulWidget {
  final bool showBackButton;

  const YoutubeListeningScreen({super.key, this.showBackButton = true});

  @override
  State<YoutubeListeningScreen> createState() => _YoutubeListeningScreenState();
}

class _YoutubeListeningScreenState extends State<YoutubeListeningScreen> {
  late final YoutubeListeningRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = YoutubeListeningRepository(
      apiBaseUrl: const String.fromEnvironment('YOUTUBE_LISTENING_API_URL'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: widget.showBackButton ? IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: theme.colorScheme.onSurface,
            size: 19,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ) : null,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.headphones_rounded,
                color: theme.colorScheme.surface,
                size: 17,
              ),
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'You',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.normal,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(
                    text: 'Listen',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            children: [
              if (_repository.usesBundledCatalog)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('Searching the bundled clip catalog'),
                ),
              Expanded(child: YoutubeSearchTab(repository: _repository)),
            ],
          ),
        ),
      ),
    );
  }
}
