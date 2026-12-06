import 'package:flutter/material.dart';

import '../../data/datasources/chatgpt_connection_remote_data_source.dart';

class ChatGptLinkDialog extends StatefulWidget {
  const ChatGptLinkDialog({super.key, this.initialCode});

  final String? initialCode;

  @override
  State<ChatGptLinkDialog> createState() => _ChatGptLinkDialogState();
}

class _ChatGptLinkDialogState extends State<ChatGptLinkDialog> {
  late final _controller = TextEditingController(text: widget.initialCode);
  bool _isSubmitting = false;
  bool _approved = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    final code = _controller.text.trim();
    if (!RegExp(r'^[A-Za-z0-9_-]{24}$').hasMatch(code)) {
      setState(() => _error = 'Enter the one-time code shown in ChatGPT.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final approved = await ChatGptConnectionRemoteDataSource().approve(code);
      if (!mounted) return;
      setState(() {
        _approved = approved;
        if (!approved) _error = 'This code expired or was already used.';
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not approve the code. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Link ChatGPT'),
      content: _approved
          ? const Text('Code approved. Return to ChatGPT and choose Continue.')
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This lets ChatGPT read your Easy English practice '
                    'sessions and save reports. '
                    '${widget.initialCode == null ? 'Enter the code shown in ChatGPT.' : 'Approve if you started this connection in ChatGPT.'}',
                  ),
                  if (widget.initialCode == null) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _controller,
                      enabled: !_isSubmitting,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        labelText: 'One-time link code',
                        errorText: _error,
                      ),
                    ),
                  ] else if (_error case final error?) ...[
                    const SizedBox(height: 12),
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(_approved ? 'Done' : 'Cancel'),
        ),
        if (!_approved)
          FilledButton(
            onPressed: _isSubmitting ? null : _approve,
            child: Text(_isSubmitting ? 'Approving…' : 'Approve'),
          ),
      ],
    );
  }
}
