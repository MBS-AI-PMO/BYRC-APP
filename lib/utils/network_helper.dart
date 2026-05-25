import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkHelper {
  NetworkHelper._();

  static final Connectivity _connectivity = Connectivity();

  /// Returns true when device has Wi‑Fi or mobile data.
  static Future<bool> hasInternetConnection() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isEmpty) return false;
    return results.any(
      (r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );
  }
}
