import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_client.dart';
import '../../data/auth_service.dart';
import '../../domain/entities/telegram_membership_status.dart';

class TelegramMembershipGate extends StatefulWidget {
  const TelegramMembershipGate({
    super.key,
    required this.child,
    this.apiClient,
    this.consumeLoginMembership,
  });

  final Widget child;
  final ApiClient? apiClient;
  final TelegramMembershipStatus? Function()? consumeLoginMembership;

  @override
  State<TelegramMembershipGate> createState() => _TelegramMembershipGateState();
}

class _TelegramMembershipGateState extends State<TelegramMembershipGate>
    with WidgetsBindingObserver {
  static const _recheckInterval = Duration(minutes: 2);
  static const _endpoint = '/api/v1/telegram-membership/';
  late final ApiClient _api = widget.apiClient ?? ApiClient();

  bool _busy = false;
  bool _allowed = false;
  bool _linked = false;
  bool _statusLoaded = false;
  Timer? _recheckTimer;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initialStatus = widget.consumeLoginMembership?.call();
    if (initialStatus == null) {
      _check();
    } else {
      _allowed = initialStatus.allowed;
      _linked = initialStatus.linked;
      _statusLoaded = true;
    }
    _scheduleRechecks();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recheckTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _check();
      _scheduleRechecks();
    } else {
      _recheckTimer?.cancel();
    }
  }

  void _scheduleRechecks() {
    _recheckTimer?.cancel();
    _recheckTimer = Timer.periodic(_recheckInterval, (_) => _check());
  }

  Future<void> _check({bool connect = false, bool showResult = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });

    try {
      final response = connect
          ? await _api.post(_endpoint, {})
          : await _api.get(_endpoint);
      if (response.statusCode != 200) {
        throw StateError('Telegram membership check failed.');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      final allowed = data['allowed'] == true;
      final accessRevoked = _allowed && !allowed;
      setState(() {
        _allowed = allowed;
        _linked = data['linked'] == true;
        _statusLoaded = true;
        if (!_allowed && showResult) {
          _message = _linked
              ? 'Join and verify your subscription in the bot, then try again here.'
              : 'Open the bot and tap Start to connect your account.';
        }
      });

      if (accessRevoked) {
        // Return from any open lesson to the gate on the signed-in route.
        final gateRoute = ModalRoute.of(context);
        if (gateRoute != null) {
          Navigator.of(context).popUntil((route) => route == gateRoute);
        }
      }

      final botUrl = data['bot_url'] as String?;
      if (connect && !_allowed && botUrl != null) {
        await _openTelegram(Uri.parse(botUrl));
      } else if (connect && !_linked && !_allowed) {
        setState(() => _message = 'Tap Verify membership to check your link.');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Telegram verification is unavailable. Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openTelegram(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Keep the screen available so the learner can retry.
    }
    if (mounted) {
      setState(() => _message = 'Could not open Telegram. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_allowed) return widget.child;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    !_statusLoaded
                        ? (_busy ? 'Checking access' : 'Could not check access')
                        : 'Join Easy English on Telegram',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_statusLoaded) ...[
                    const SizedBox(height: 12),
                    Text(
                      _linked
                          ? 'Open the Telegram bot to join the channel and verify your subscription.'
                          : 'Open the Telegram bot and tap Start. Follow the bot’s instructions to join and verify your subscription.',
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : () => _check(connect: true),
                      child: const Text('Open Telegram bot'),
                    ),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(_message!),
                  ],
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: LinearProgressIndicator(),
                    )
                  else
                    OutlinedButton(
                      onPressed: () => _check(showResult: true),
                      child: Text(
                        !_statusLoaded ? 'Retry' : 'Verify membership',
                      ),
                    ),
                  TextButton(
                    onPressed: AuthService.instance.signOut,
                    child: const Text('Sign out'),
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
