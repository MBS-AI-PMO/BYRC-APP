import 'package:flutter/material.dart';

import '../utils/app_buttons.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import '../utils/network_helper.dart';

/// Shown at startup when device has no Wi‑Fi / mobile data.
/// Note: Android does not show a system "internet permission" dialog — INTERNET is granted at install.
class InternetAccessView extends StatefulWidget {
  final VoidCallback onConnected;

  const InternetAccessView({super.key, required this.onConnected});

  @override
  State<InternetAccessView> createState() => _InternetAccessViewState();
}

class _InternetAccessViewState extends State<InternetAccessView> {
  bool _checking = false;
  String? _status;

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _status = null;
    });

    final online = await NetworkHelper.hasInternetConnection();

    if (!mounted) return;
    setState(() {
      _checking = false;
      _status = online
          ? 'Connection OK. Tap Continue.'
          : 'Still offline. Turn on Wi‑Fi or mobile data, then tap Check again.';
    });

    if (online) {
      widget.onConnected();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.wifi_off_rounded,
                size: 72,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(height: 24),
              Text(
                'Internet required',
                textAlign: TextAlign.center,
                style: AppFonts.homeAppBarTitle.copyWith(
                  color: AppColors.primaryGreen,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'BYRC app needs internet for sign in, registration, bookings, and password reset.\n\n'
                'Please enable Wi‑Fi or mobile data. No separate permission popup appears on Android — '
                'only turn on your connection.',
                textAlign: TextAlign.center,
                style: AppFonts.welcomeLabel.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              if (_status != null) ...[
                const SizedBox(height: 16),
                Text(
                  _status!,
                  textAlign: TextAlign.center,
                  style: AppFonts.welcomeLabel.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(),
              OutlinedButton(
                onPressed: _checking ? null : _check,
                style: AppButtons.primaryOutlined,
                child: _checking
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Check connection'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _checking ? null : _check,
                style: AppButtons.primaryElevated,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
