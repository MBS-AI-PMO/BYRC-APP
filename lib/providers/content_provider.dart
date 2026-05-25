import 'package:flutter/foundation.dart';

import '../data/services/content_api_service.dart';

class ContentProvider extends ChangeNotifier {
  ContentProvider({ContentApiService? contentApiService})
      : _contentApiService = contentApiService ?? ContentApiService();

  final ContentApiService _contentApiService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<dynamic> _services = [];
  List<dynamic> get services => _services;

  Future<void> loadMobileServices() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _contentApiService.getMobileServices();
      final data = response['data'];
      if (data is Map<String, dynamic> && data['data'] is List) {
        _services = List<dynamic>.from(data['data'] as List);
      } else if (data is List) {
        _services = List<dynamic>.from(data);
      } else {
        _services = [];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
