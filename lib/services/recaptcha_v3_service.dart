import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../config/app_api_config.dart';

/// reCAPTCHA v3 via hidden WebView (same as website `grecaptcha.execute`).
/// Domain must match Google console — use BYRC website host, not bare balochistan.gov.pk.
class RecaptchaV3Service {
  RecaptchaV3Service._();

  static final RecaptchaV3Service instance = RecaptchaV3Service._();

  static const Duration _timeout = Duration(seconds: 30);

  /// Hostname allowed in reCAPTCHA admin (website runs on BYRC subdomain).
  static const String _baseUrl = 'https://byrc.balochistan.gov.pk';

  late final WebViewController controller;
  bool _initialized = false;
  bool _grecaptchaReady = false;
  Completer<void>? _readyCompleter;
  Completer<String>? _tokenCompleter;

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x01000000))
      ..addJavaScriptChannel(
        'RecaptchaChannel',
        onMessageReceived: _onChannelMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (error) {
            _tokenCompleter?.completeError(
              Exception(
                error.description.isNotEmpty
                    ? error.description
                    : 'reCAPTCHA could not load. Check internet.',
              ),
            );
          },
        ),
      );

    _readyCompleter = Completer<void>();
    final siteKey = AppApiConfig.recaptchaSiteKey;
    controller.loadHtmlString(
      '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width"></head>
<body>
<script src="https://www.google.com/recaptcha/api.js?render=$siteKey"></script>
<script>
  function postToken(t) { RecaptchaChannel.postMessage('TOKEN:' + (t || '')); }
  function postError(e) {
    var m = (e && e.message) ? e.message : String(e);
    RecaptchaChannel.postMessage('ERROR:' + m);
  }
  function notifyReady() { RecaptchaChannel.postMessage('READY'); }
  (function waitForGrecaptcha() {
    if (typeof grecaptcha !== 'undefined' && grecaptcha.ready) {
      grecaptcha.ready(notifyReady);
    } else {
      setTimeout(waitForGrecaptcha, 150);
    }
  })();
</script>
</body>
</html>
''',
      baseUrl: _baseUrl,
    );
  }

  void _onChannelMessage(JavaScriptMessage message) {
    final data = message.message.trim();

    if (data == 'READY') {
      _grecaptchaReady = true;
      if (_readyCompleter != null && !_readyCompleter!.isCompleted) {
        _readyCompleter!.complete();
      }
      return;
    }

    final completer = _tokenCompleter;
    if (completer == null || completer.isCompleted) return;

    if (data.startsWith('ERROR:')) {
      completer.completeError(Exception(data.substring(6).trim()));
      return;
    }

    if (data.startsWith('TOKEN:')) {
      final token = data.substring(6).trim();
      if (token.isEmpty || token.length < 80) {
        completer.completeError(
          Exception(
            'reCAPTCHA token invalid. Add $_baseUrl in Google reCAPTCHA console domains.',
          ),
        );
        return;
      }
      completer.complete(token);
    }
  }

  Future<void> _waitUntilReady() async {
    ensureInitialized();
    if (_grecaptchaReady) return;
    await (_readyCompleter ??= Completer<void>()).future.timeout(
      _timeout,
      onTimeout: () => throw TimeoutException(
        'reCAPTCHA did not load. Check internet and try again.',
      ),
    );
  }

  /// Call after app start so first login/register is faster.
  Future<void> warmUp() => _waitUntilReady();

  Future<String> getToken(String action) async {
    await _waitUntilReady();

    if (_tokenCompleter != null && !_tokenCompleter!.isCompleted) {
      throw StateError('reCAPTCHA busy, try again');
    }

    _tokenCompleter = Completer<String>();
    final siteKey = AppApiConfig.recaptchaSiteKey;
    final safeAction = action.replaceAll("'", r"\'");

    try {
      await controller.runJavaScript('''
        (function() {
          try {
            grecaptcha.ready(function() {
              grecaptcha.execute('$siteKey', { action: '$safeAction' })
                .then(function(t) { postToken(t); })
                .catch(postError);
            });
          } catch (e) { postError(e); }
        })();
      ''');

      return await _tokenCompleter!.future.timeout(
        _timeout,
        onTimeout: () => throw TimeoutException('reCAPTCHA timed out'),
      );
    } finally {
      _tokenCompleter = null;
    }
  }
}
