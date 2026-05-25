import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../services/recaptcha_v3_service.dart';

/// Hidden WebView — required for Google reCAPTCHA v3 on mobile.
class RecaptchaHost extends StatefulWidget {
  const RecaptchaHost({super.key});

  @override
  State<RecaptchaHost> createState() => _RecaptchaHostState();
}

class _RecaptchaHostState extends State<RecaptchaHost> {
  @override
  void initState() {
    super.initState();
    RecaptchaV3Service.instance.ensureInitialized();
  }

  @override
  Widget build(BuildContext context) {
    // Android WebView needs non-zero size to run JS reliably.
    return Positioned(
      left: 0,
      top: 0,
      width: 200,
      height: 200,
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.01,
          child: WebViewWidget(
            controller: RecaptchaV3Service.instance.controller,
          ),
        ),
      ),
    );
  }
}
