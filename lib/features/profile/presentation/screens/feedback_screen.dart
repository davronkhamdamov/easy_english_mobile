import 'package:flutter/material.dart';

import '../../../../core/network/api_client.dart';
import '../../../../design_system/design_system.dart';
import '../../domain/entities/feedback_category.dart';
import '../../domain/repositories/profile_repository.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.repository});

  final ProfileRepository repository;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const _titleLimit = 120;
  static const _messageLimit = 4000;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  var _category = FeedbackCategory.feedback;
  ({FeedbackCategory category, String title, String message})? _lastAttempt;
  String? _idempotencyKey;
  bool _sending = false;
  bool _sendFailed = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_formKey.currentState!.validate()) return;

    final draft = (
      category: _category,
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
    );
    if (draft != _lastAttempt) {
      _idempotencyKey = ApiClient.newIdempotencyKey();
      _lastAttempt = draft;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _sendFailed = false;
    });

    try {
      await widget.repository.submitFeedback(
        category: draft.category,
        title: draft.title,
        message: draft.message,
        idempotencyKey: _idempotencyKey!,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendFailed = true;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  String? _validateText(String? value, int limit, String emptyMessage) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return emptyMessage;
    if (text.runes.length > limit) return 'Use at most $limit characters.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        appBar: AppBar(title: const Text('Send feedback')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<FeedbackCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: FeedbackCategory.feedback,
                        child: Text('General feedback'),
                      ),
                      DropdownMenuItem(
                        value: FeedbackCategory.report,
                        child: Text('Report a problem'),
                      ),
                      DropdownMenuItem(
                        value: FeedbackCategory.suggestion,
                        child: Text('Suggest an improvement'),
                      ),
                    ],
                    onChanged: _sending
                        ? null
                        : (value) => setState(() => _category = value!),
                  ),
                  AppSpacing.gapVerticalMd,
                  TextFormField(
                    controller: _titleController,
                    enabled: !_sending,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    maxLength: _titleLimit,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _validateText(value, _titleLimit, 'Enter a title.'),
                  ),
                  AppSpacing.gapVerticalMd,
                  TextFormField(
                    controller: _messageController,
                    enabled: !_sending,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 5,
                    maxLines: 8,
                    maxLength: _messageLimit,
                    decoration: InputDecoration(
                      labelText: 'Details',
                      alignLabelWithHint: true,
                      border: const OutlineInputBorder(),
                      hintText: switch (_category) {
                        FeedbackCategory.feedback => 'Tell us what you think.',
                        FeedbackCategory.report => 'What happened and where?',
                        FeedbackCategory.suggestion =>
                          'What would you improve?',
                      },
                    ),
                    validator: (value) => _validateText(
                      value,
                      _messageLimit,
                      'Enter some details.',
                    ),
                  ),
                  if (_sendFailed) ...[
                    AppSpacing.gapVerticalMd,
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Could not send your feedback. Please try again.',
                        style: TextStyle(color: colors.error),
                      ),
                    ),
                  ],
                  AppSpacing.gapVerticalLg,
                  DSButton(
                    text: 'Send feedback',
                    onPressed: _send,
                    isLoading: _sending,
                    fullWidth: true,
                    customBackgroundColor: colors.primary,
                    customTextColor: colors.onPrimary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
