import 'package:flutter/foundation.dart';

import '../data/services/booking_api_service.dart';

class BookingProvider extends ChangeNotifier {
  BookingProvider({BookingApiService? bookingApiService})
      : _bookingApiService = bookingApiService ?? BookingApiService();

  final BookingApiService _bookingApiService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<dynamic> _bookings = [];
  List<dynamic> get bookings => _bookings;

  Future<void> loadBookings() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _bookingApiService.getBookings();
      final data = response['data'];
      if (data is List) {
        _bookings = List<dynamic>.from(data);
      } else {
        _bookings = [];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
