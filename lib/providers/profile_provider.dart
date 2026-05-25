import 'package:flutter/foundation.dart';

import '../data/services/profile_api_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({ProfileApiService? profileApiService})
      : _profileApiService = profileApiService ?? ProfileApiService();

  final ProfileApiService _profileApiService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _loaded = false;
  bool get loaded => _loaded;

  Map<String, dynamic>? _profile;
  Map<String, dynamic>? get profile => _profile;
  Map<String, dynamic>? _completion;
  Map<String, dynamic>? get completion => _completion;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Map<String, dynamic> get user {
    return _asStringKeyMap(_profile?['user']);
  }

  Map<String, dynamic> get youthProfile {
    return _asStringKeyMap(_profile?['youth_profile']);
  }

  List<Map<String, dynamic>> get documents {
    final raw = _profile?['documents'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => _asStringKeyMap(e))
          .toList();
    }
    return const [];
  }

  static Map<String, dynamic> _asStringKeyMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((key, val) => MapEntry(key.toString(), val));
    return const {};
  }

  Map<String, dynamic> _normalizeProfileResponse(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map) {
      final normalized = _asStringKeyMap(data);
      if (normalized['user'] is Map || normalized['youth_profile'] is Map) {
        return normalized;
      }
    }

    return {
      'user': _asStringKeyMap(response['user']),
      'youth_profile': _asStringKeyMap(response['youth_profile']),
      'documents': response['documents'] is List
          ? (response['documents'] as List)
              .whereType<Map>()
              .map((e) => _asStringKeyMap(e))
              .toList()
          : <Map<String, dynamic>>[],
    };
  }

  Map<String, dynamic> _normalizeCompletion(Map<String, dynamic> response) {
    final direct = response['completion_percentages'];
    if (direct is Map) {
      return _asStringKeyMap(direct);
    }
    final data = response['data'];
    if (data is Map) {
      final nested = data['completion_percentages'];
      if (nested is Map) {
        return _asStringKeyMap(nested);
      }
    }
    return const {
      'personal': 0,
      'educational': 0,
      'documents': 0,
      'overall': 0,
    };
  }

  String get displayName {
    final user = _profile?['user'];
    if (user is Map<String, dynamic>) {
      return user['name']?.toString() ?? 'User';
    }
    return 'User';
  }

  String get profileImagePath {
    final user = _profile?['user'];
    if (user is Map<String, dynamic>) {
      return user['profile_image']?.toString() ?? '';
    }
    return '';
  }

  int get personalCompletion => _completion?['personal'] is num
      ? (_completion!['personal'] as num).round()
      : 0;
  int get educationalCompletion => _completion?['educational'] is num
      ? (_completion!['educational'] as num).round()
      : 0;
  int get documentsCompletion => _completion?['documents'] is num
      ? (_completion!['documents'] as num).round()
      : 0;
  int get overallCompletion => _completion?['overall'] is num
      ? (_completion!['overall'] as num).round()
      : 0;

  Future<void> loadAll() async {
    if (_loaded) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    await Future.wait([loadProfile(), loadCompletion()]);
    _loaded = true;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadProfile() async {
    try {
      final response = await _profileApiService.getStudentProfile();
      _profile = _normalizeProfileResponse(response);
      _errorMessage = null;
    } catch (e) {
      // Keep last good profile during background refresh failures.
      if (_profile == null) {
        _errorMessage = e.toString();
      }
    }
  }

  Future<void> loadCompletion() async {
    try {
      final response = await _profileApiService.checkProfileCompletion();
      _completion = _normalizeCompletion(response);
    } catch (e) {
      _completion ??= const {
        'personal': 0,
        'educational': 0,
        'documents': 0,
        'overall': 0,
      };
      _errorMessage ??= e.toString();
    } finally {
      // loading flag handled by caller to avoid flicker
    }
  }

  /// Apply profile update response without waiting for another GET.
  void applyProfileUpdate(Map<String, dynamic> response) {
    final updatedUser = _asStringKeyMap(response['user']);
    final updatedYouth = _asStringKeyMap(response['youth_profile']);
    if (updatedUser.isEmpty && updatedYouth.isEmpty) return;

    _profile = {
      'user': updatedUser.isNotEmpty ? updatedUser : user,
      'youth_profile': updatedYouth.isNotEmpty ? updatedYouth : youthProfile,
      'documents': documents,
    };
    notifyListeners();
  }

  void applyUploadedDocument(Map<String, dynamic> document) {
    final normalized = _asStringKeyMap(document);
    if (normalized.isEmpty) return;

    final current = List<Map<String, dynamic>>.from(documents);
    final type = normalized['type']?.toString();
    if (type != null && type.isNotEmpty) {
      current.removeWhere((doc) => doc['type']?.toString() == type);
    }
    current.add(normalized);

    _profile = {
      'user': user,
      'youth_profile': youthProfile,
      'documents': current,
    };
    notifyListeners();
  }

  Future<void> reload() async {
    _loaded = false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.wait([loadProfile(), loadCompletion()]);
      _loaded = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh completion only (no profile GET) — safe for periodic polling.
  Future<void> refreshCompletion() async {
    await loadCompletion();
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    await loadProfile();
    notifyListeners();
  }

  void reset() {
    _profile = null;
    _completion = null;
    _errorMessage = null;
    _loaded = false;
    _isLoading = false;
    notifyListeners();
  }
}
