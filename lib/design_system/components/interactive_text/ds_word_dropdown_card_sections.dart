part of 'ds_word_dropdown.dart';

extension _DSWordDropdownCardSections on _DSWordDropdownCardState {
  Widget _buildLoadingBody(bool isDark) {
    final word = widget.loadingWord ?? widget.info?.word ?? 'Loading word...';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      word,
                      style: AppTypography.h2.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDark
                          ? AppColors.primaryLight
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              color: isDark
                  ? AppColors.darkTextMuted
                  : AppColors.lightTextMuted,
              onPressed: widget.onClose,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isDark ? AppColors.primaryLight : AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Searching vocabulary & definitions...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildArrowPointer({required bool isUp, required bool isDark}) {
    final arrowColor = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.pureWhite;

    final targetX = widget.arrowX ?? (widget.maxWidth * widget.arrowOffset);
    // CustomPaint is 16px wide and 8px tall (half-width = 8px)
    final leftPos = (targetX - 8.0).clamp(12.0, widget.maxWidth - 28.0);

    return SizedBox(
      width: widget.maxWidth,
      height: 8,
      child: Stack(
        children: [
          Positioned(
            left: leftPos,
            child: CustomPaint(
              size: const Size(16, 8),
              painter: _TrianglePainter(color: arrowColor, isPointingUp: isUp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    final info = widget.info!;
    final cefrColor = _getCefrColor(info.cefrLevel);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Word & Phonetic
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: InkWell(
                      onTap: () {
                        widget.onClose();
                        WordDefinitionScreen.open(context, word: info.word);
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              info.word,
                              style: AppTypography.h2.copyWith(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (info.cefrLevel.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    // CEFR Badge (compact)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.0,
                      ),
                      decoration: BoxDecoration(
                        color: cefrColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: cefrColor.withValues(alpha: 0.4),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        info.cefrLevel,
                        style: TextStyle(
                          color: cefrColor,
                          fontSize: 9.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  if (info.partOfSpeech.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    // Part of Speech Badge (compact)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.0,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.pureWhite.withValues(alpha: 0.1)
                            : AppColors.pitchBlack.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        formatPartOfSpeechShort(info.partOfSpeech),
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                          fontSize: 9.5,
                          fontStyle: FontStyle.italic,
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (info.phonetic.isNotEmpty) ...[
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      info.phonetic,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: isDark
                            ? AppColors.accentGreen
                            : AppColors.primary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (info.audioUrl != null) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _playPronunciation,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color:
                                (isDark
                                        ? AppColors.accentGreen
                                        : AppColors.primary)
                                    .withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isPlayingAudio
                                ? Icons.volume_up_rounded
                                : Icons.volume_down_rounded,
                            size: 15,
                            color: isDark
                                ? AppColors.accentGreen
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),

        // Close Button
        InkWell(
          onTap: widget.onClose,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Icon(
              Icons.close_rounded,
              size: 18,
              color: isDark
                  ? AppColors.darkTextMuted
                  : AppColors.lightTextMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefinition(bool isDark) {
    final info = widget.info!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.pureWhite.withValues(alpha: 0.04)
            : AppColors.pitchBlack.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 6),
            child: Icon(
              Icons.menu_book_rounded,
              size: 13,
              color: isDark ? AppColors.accentGreen : AppColors.primary,
            ),
          ),
          Expanded(
            child: Text(
              info.definition,
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExample(bool isDark) {
    final info = widget.info!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: (isDark ? AppColors.accentGreen : AppColors.primary)
                .withValues(alpha: 0.8),
            width: 3,
          ),
        ),
      ),
      child: Text(
        '“${info.example}”',
        style: TextStyle(
          fontSize: 12.5,
          fontStyle: FontStyle.italic,
          height: 1.3,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
        ),
      ),
    );
  }

  Widget _buildTags(bool isDark) {
    final info = widget.info!;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (info.synonyms.isNotEmpty) ...[
          Text(
            'Synonyms:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          ...info.synonyms
              .take(3)
              .map(
                (syn) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.pureWhite.withValues(alpha: 0.08)
                        : AppColors.pitchBlack.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.pureWhite.withValues(alpha: 0.12)
                          : AppColors.pitchBlack.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    syn,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }

  Widget _buildFooterActions(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Save to Word Bank toggle button
        InkWell(
          onTap: _handleToggleSave,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _isSaved
                  ? AppColors.success.withValues(alpha: 0.15)
                  : (isDark
                        ? AppColors.pureWhite.withValues(alpha: 0.08)
                        : AppColors.pitchBlack.withValues(alpha: 0.05)),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isSaved
                    ? AppColors.success.withValues(alpha: 0.5)
                    : AppColors.transparent,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isSaved
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                  size: 15,
                  color: _isSaved
                      ? AppColors.success
                      : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextPrimary),
                ),
                const SizedBox(width: 5),
                Text(
                  _isSaved ? 'Saved in Bank' : 'Save Word',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _isSaved
                        ? AppColors.success
                        : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Quick Definition, Copy, and Pronounce buttons
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                widget.onClose();
                WordDefinitionScreen.open(context, word: widget.info!.word);
              },
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Icon(
                  Icons.auto_stories_outlined,
                  size: 17,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: _handleCopy,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: _playPronunciation,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Icon(
                  Icons.volume_up_rounded,
                  size: 18,
                  color: isDark ? AppColors.accentGreen : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
