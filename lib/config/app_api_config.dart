class AppApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://apibyrc.balochistan.gov.pk/public/api',
  );

  // Mobile app credentials from Laravel mobile_app_credentials table.
  static const String appId = String.fromEnvironment(
    'MOBILE_APP_ID',
    defaultValue: 'BYRC-APP-XWJOXGBR',
  );

  static const String appKey = String.fromEnvironment(
    'MOBILE_APP_KEY',
    defaultValue: 'ugb4kWjMDNZCjof4oONOyXHUJfaWh2gdFSczY2yGc1Ms2UMi',
  );

  /// Same as website `src/config/recaptcha.js` → `6LeXqessAAAAAO5tQyX9wcK8u956F0mb1Sa1igTF`
  static const String recaptchaSiteKey = String.fromEnvironment(
    'RECAPTCHA_SITE_KEY',
    defaultValue: '6LeXqessAAAAAO5tQyX9wcK8u956F0mb1Sa1igTF',
  );

  /// Domain used by reCAPTCHA WebView (must be listed in Google reCAPTCHA console).
  static const String recaptchaOrigin = 'https://byrc.balochistan.gov.pk';
}
